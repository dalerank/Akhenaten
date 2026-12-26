#include <SDL.h>

#include <SDL_mixer.h>

#include "sound/sound.h"
#include "sound/sound_video_stream.h"
#include "core/xvalue.h"
#include "sound/sound_music.h"
#include "sound/sound_speech.h"
#include "sound/channel.h"
#include "sound/sound_city.h"
#include "city/constants.h"
#include "content/file_formats.h"
#include "core/log.h"
#include "core/calc.h"
#include "game/game_config.h"
#include "platform/platform.h"
#include "platform/vita/vita.h"
#include "core/thread_pools.h"
#include "das/das_vm.h"
#include "js/js_register.h"

#include "lame_helper.h"

#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <vector>
#include <map>
#include <atomic>
#include <mutex>

#ifdef __vita__
#include <psp2/io/fcntl.h>
#endif

#define AUDIO_RATE 22050
#define AUDIO_FORMAT AUDIO_S16
#define AUDIO_CHANNELS 2
#define AUDIO_BUFFERS 1024

#if SDL_VERSION_ATLEAST(2, 0, 7)
#define USE_SDL_AUDIOSTREAM
#endif

#define HAS_AUDIOSTREAM() (platform_sdl_version_at_least(2, 0, 7))

const e_sound_type_tokens_t ANK_CONFIG_ENUM(e_sound_type_tokens);

#ifdef __vita__
static struct {
    char filename[FILE_NAME_MAX];
    char* buffer;
    int size;
} vita_music_data;
#endif

struct city_sound_file_t {
    xstring id;
    xstring file;
    bool stream;
};
ANK_CONFIG_STRUCT(city_sound_file_t, id, file, stream)
using city_sound_files_t = svector<city_sound_file_t, 96>;
static das_config_table_of<city_sound_files_t> city_sounds_table("city_sounds");

void ANK_REGISTER_CONFIG_ITERATOR(config_load_city_sounds) {
    city_sound_files_t files;
    city_sounds_table.load(city_sounds_table.name, files);
    sound_city().clear_names();
    int channel = SOUND_CHANNEL_CITY_MIN;
    for (const city_sound_file_t& sound : files) {
        sound_city().set_name(channel, sound.id, sound.stream);
        sound_manager().update_channel(channel, sound.file.c_str());
        ++channel;
    }
}

sound_video_stream_t& sound_video_stream() {
    return xvalue<sound_video_stream_t>::ref();
}

struct music_player_t {
    Mix_Music* music;
    vfs::reader current_music_data;

    // Main thread only.
    std::map<std::string, vfs::reader> cached_chunks;
};

struct music_format {
    const int flag;
    pcstr desc;
};

sound_manager_t& sound_manager() {
    return xvalue<sound_manager_t>::ref();
}

// OG hands the 0..100 volume setting straight to Miles, whose scale is 0..127 (miles_sdl.c to_mixer_volume).
static int settings_volume_to_mixer(int volume) {
    return calc_bound(volume, 0, 127) * MIX_MAX_VOLUME / 127;
}

Mix_MusicType get_music_type(pcstr filename) {
    if (vfs::file_has_extension(filename, "mp3")) {
        return MUS_MP3;
    }
    if (vfs::file_has_extension(filename, "wav")) {
        return MUS_WAV;
    }
    if (vfs::file_has_extension(filename, "ogg")) {
        return MUS_OGG;
    }
    return MUS_NONE;
}

vfs::reader load_music_data(pcstr filename, Mix_MusicType& music_type) {
    music_type = get_music_type(filename);

    // Prefer native Mix MP3 (minimp3) when available; lame→WAV is the fallback
    // for builds where SDL2_mixer was compiled without MIX_INIT_MP3.
    if (platform.is_android() && music_type == MUS_MP3) {
        vfs::reader raw = vfs::file_open(filename, "rb");
        if (raw) {
            return raw;
        }
        lame_helper helper;
        vfs::reader decoded = helper.decode(filename);
        if (decoded) {
            music_type = MUS_WAV;
            return decoded;
        }
    }

    return vfs::file_open(filename, "rb");
}

void sound_manager_t::init() {
    if (!_music_player) {
        _music_player = new music_player_t();
    }

    open();
    allocate_channels();
    load_formats();
    lame_helper::init_decoder_tables();
}

void sound_manager_t::set_volume(int b, int e, int percentage) {
    for (int i = b; i <= e; i++) {
        set_channel_volume(i, percentage);
    }
}

void sound_manager_t::shutdown() {
    close();

    unload_formats();

    delete _music_player;
    _music_player = nullptr;
}

// Touches no shared state, so it may run on a worker thread.
static vfs::reader read_chunk_file(vfs::path filename) {
    vfs::path converted_wav(filename);
    auto format = get_format_from_file(filename);
    if (format == FILE_FORMAT_MP3) {
        converted_wav.change_extension("wav");
        if (vfs::file_exists(converted_wav)) {
            return vfs::file_open(converted_wav);
        }
        if constexpr (platform.is_android()) {
            // Prefer raw MP3 bytes — Mix_LoadWAV decodes when MIX_INIT_MP3 (minimp3) is on.
            vfs::reader raw = vfs::file_open(filename);
            if (raw) {
                return raw;
            }
        }
        lame_helper helper;
        return helper.decode(filename);
    }

    return vfs::file_open(converted_wav);
}

static bool is_chunk_format(pcstr filename) {
    auto format = get_format_from_file(filename);
    return format == FILE_FORMAT_MP3 || format == FILE_FORMAT_WAV;
}

void* sound_manager_t::chunk_from_reader(const vfs::reader& r) {
    if (!r) {
        return nullptr;
    }
    // Mix_LoadWAV_RW copies the samples, so the reader may go away afterwards.
    SDL_RWops* sdl_fp = SDL_RWFromConstMem(r->data(), r->size());
    return Mix_LoadWAV_RW(sdl_fp, SDL_TRUE);
}

void* sound_manager_t::load_chunk(pcstr filename, bool cache) {
    if (filename && *filename) {
        if (options.log) {
            logs::info("Sound: load chunk %s", filename);
        }

        if (is_chunk_format(filename)) {
            vfs::reader r;
            auto it = _music_player->cached_chunks.find(filename);
            if (it != _music_player->cached_chunks.end()) {
                r = it->second;
            } else {
                r = read_chunk_file(filename);
                if (cache) {
                    _music_player->cached_chunks[filename] = r;
                }
            }

            if (Mix_Chunk* chunk = (Mix_Chunk*)chunk_from_reader(r)) {
                return chunk;
            }

            // Cached raw MP3 but Mix_LoadWAV failed (old mixer without MP3) — lame→WAV.
            if (platform.is_android() && get_format_from_file(filename) == FILE_FORMAT_MP3) {
                lame_helper helper;
                r = helper.decode(filename);
                if (r) {
                    if (cache) {
                        _music_player->cached_chunks[filename] = r;
                    }
                    return chunk_from_reader(r);
                }
            }
            return nullptr;
        }

#if defined(__vita__) || defined(GAME_PLATFORM_ANDROID)
        FILE* fp = vfs::file_open_os(filename, "rb");
        if (!fp) {
            return NULL;
        }

        SDL_RWops* sdl_fp = SDL_RWFromFP(fp, SDL_TRUE);
        return Mix_LoadWAV_RW(sdl_fp, 1);
#endif
    }

    return NULL;
}

vfs::reader sound_manager_t::read_samples(vfs::path filename, int rate, uint16_t format, int channels) {
    SDL_AudioSpec spec;
    Uint8* wav = nullptr;
    Uint32 wav_size = 0;
    const auto load_wav = [&](const vfs::reader& r) {
        return r && SDL_LoadWAV_RW(SDL_RWFromConstMem(r->data(), r->size()), SDL_TRUE, &spec, &wav, &wav_size);
    };

    bool loaded = load_wav(read_chunk_file(filename));
    if (!loaded && platform.is_android() && get_format_from_file(filename) == FILE_FORMAT_MP3) {
        loaded = load_wav(lame_helper().decode(filename));
    }
    if (!loaded) {
        return {};
    }

    vfs::reader samples;
    SDL_AudioCVT cvt;
    if (SDL_BuildAudioCVT(&cvt, spec.format, spec.channels, spec.freq, format, (Uint8)channels, rate) >= 0) {
        const int sample_size = SDL_AUDIO_BITSIZE(spec.format) / 8 * spec.channels;
        cvt.len = (int)wav_size / sample_size * sample_size;
        cvt.buf = (Uint8*)calloc(cvt.len_mult, cvt.len);
        if (cvt.buf) {
            memcpy(cvt.buf, wav, cvt.len);
            SDL_ConvertAudio(&cvt);
            const int size = cvt.len_cvt;
            void* data = realloc(cvt.buf, std::max(size, 1));
            samples = std::make_shared<vfs::data_reader>(filename, data ? data : cvt.buf, size);
        }
    }
    SDL_FreeWAV(wav);
    return samples;
}

bool sound_manager_t::request_samples(int channel, pcstr filename) {
    if (!is_chunk_format(filename) || !vfs::extract_pack_path(filename).empty()) {
        return false;
    }

    int rate = 0;
    Uint16 format = 0;
    int channels = 0;
    if (!threading::task_pool().get_thread_count() || !Mix_QuerySpec(&rate, &format, &channels)) {
        return false;
    }

    if (options.log) {
        logs::info("Sound: load samples %s", filename);
    }

    _channels[channel].pending_samples = threading::task_pool().submit_task(
      [path = vfs::path(filename), rate, format, channels] { return read_samples(path, rate, format, channels); });
    return true;
}

void sound_manager_t::start_channel(int channel) {
    channel_t& ch = _channels[channel];
    ch.play_requested = false;
    if (!ch.chunk) {
        return;
    }

    if (ch.panned) {
        set_channel_panning(channel, ch.left_pan, ch.right_pan);
    } else {
        Mix_SetPanning(channel, 255, 255);
    }
    set_channel_volume(channel, ch.volume);

    if (Mix_PlayChannelTimed(channel, (Mix_Chunk*)ch.chunk, 0, -1) >= 0) {
        ch.playing = true;
    }
}

void sound_manager_t::poll_pending_chunks() {
    for (int i = 0, size = (int)_channels.size(); i < size; i++) {
        channel_t& ch = _channels[i];
        if (ch.pending_samples.valid()
            && ch.pending_samples.wait_for(std::chrono::seconds(0)) == std::future_status::ready) {
            ch.samples = ch.pending_samples.get();
            if (ch.samples) {
                ch.chunk = Mix_QuickLoad_RAW((Uint8*)ch.samples->data(), ch.samples->size());
            }
            start_channel(i);
        }

        if (!ch.pending.valid() || ch.pending.wait_for(std::chrono::seconds(0)) != std::future_status::ready) {
            continue;
        }

        vfs::reader r = ch.pending.get();
        _music_player->cached_chunks[ch.filename.c_str()] = r;
        if (!ch.chunk) {
            ch.chunk = chunk_from_reader(r);
        }
        if (ch.play_requested) {
            start_channel(i);
        }
    }
}

void sound_manager_t::begin_frame() {
    if (!_music_player) {
        return;
    }

    if (initialized) {
        poll_pending_chunks();

        for (int i = 0, size = (int)_channels.size(); i < size; i++) {
            _channels[i].playing = _channels[i].chunk && Mix_Playing(i);
        }

        // The enhanced city ambience sets each voice's volume itself (sound_city_play).
        if (!game_features::gameplay_enhanced_city_ambient) {
            const auto city_volume = calc_bound(game_features::gameopt_sound_city_volume.to_int(), 0, 100);
            for (int i = SOUND_CHANNEL_CITY_MIN; i <= SOUND_CHANNEL_CITY_MAX; i++) {
                set_channel_volume(i, sound_city().channel_volume(i, city_volume));
            }
        }

        const auto effects_volume = calc_bound(game_features::gameopt_sound_effects_volume.to_int(), 0, 100);
        set_volume(SOUND_CHANNEL_EFFECTS_MIN, SOUND_CHANNEL_EFFECTS_MAX, effects_volume);

        const auto music_volume = calc_bound(game_features::gameopt_sound_music_volume.to_int(), 0, 100);
        Mix_VolumeMusic(settings_volume_to_mixer(music_volume));

        const auto speech_volume = calc_bound(game_features::gameopt_sound_speech_volume.to_int(), 0, 100);
        set_channel_volume(SOUND_CHANNEL_SPEECH, speech_volume);
    }

    sound_music().frame();
}

bool sound_manager_t::music_playing() {
    if (!initialized || !_music_player || !_music_player->music) {
        return false;
    }

    return Mix_PlayingMusic() != 0;
}

void sound_manager_t::init_channels() {
    initialized = true;
    for (auto &ch: _channels) {
        ch.chunk = 0;
    }
}

void sound_manager_t::init_channel(int index, vfs::path filename) {
    channel_t& ch = _channels[index];
    if (ch.filename == filename) {
        return;
    }

    if (initialized && ch.chunk) {
        Mix_HaltChannel(index);
        Mix_FreeChunk((Mix_Chunk*)ch.chunk);
    }
    ch.chunk = nullptr;
    ch.play_requested = false;
    ch.pending = {};
    ch.filename = filename;
}

void sound_manager_t::allocate_channels() {
    if (!initialized) {
        return;
    }

    int num_channels = std::min<int>(SOUND_CHANNEL_MAX, (int)_channels_info.size());

    Mix_AllocateChannels(num_channels);
    logs::info("Loading audio files");

    for (int i = 0; i < num_channels; i++) {
        init_channel(i, _channels_info[i]);
    }
}

void sound_manager_t::open() {
#ifdef USE_SDL_AUDIOSTREAM
    sound_video_stream().set_use_audiostream(HAS_AUDIOSTREAM());
#endif
    if (0 == Mix_OpenAudio(AUDIO_RATE, AUDIO_FORMAT, AUDIO_CHANNELS, AUDIO_BUFFERS)) {
        init_channels();
        return;
    }
    logs::error("Sound failed to initialize using default driver: %s", Mix_GetError());

    int num_drivers = SDL_GetNumAudioDrivers();
    for (int i = 0; i < num_drivers; i++) {
        const char* driver_name = SDL_GetAudioDriver(i);
        if (SDL_strcmp(driver_name, "disk") == 0 || SDL_strcmp(driver_name, "dummy") == 0
            || SDL_strcmp(driver_name, "dsp") == 0 || SDL_strcmp(driver_name, "oss") == 0) {
            continue;
        }

        // The former std::async "timeout" blocked in the future's destructor anyway; open on this thread.
        const bool ok = SDL_AudioInit(driver_name) == 0
                        && Mix_OpenAudio(AUDIO_RATE, AUDIO_FORMAT, AUDIO_CHANNELS, AUDIO_BUFFERS) == 0;
        if (ok) {
            logs::info("Using audio driver: %s", driver_name);
            init_channels();
            return;
        } else {
          logs::info("Not using audio driver %s, reason: %s", driver_name, SDL_GetError());
        }
    }

    logs::error("Sound failed to initialize: %s (continuing without audio)", Mix_GetError());
    int max = SDL_GetNumAudioDevices(0);
    logs::info("Number of audio devices: %d", max);

    for (int i = 0; i < max; i++) {
        logs::info("Audio device: %s", SDL_GetAudioDeviceName(i, 0));
    }
}

void sound_manager_t::close() {
    if (!initialized) {
        return;
    }

    for (int i = 0, size = static_cast<int>(_channels.size()); i < size; i++) {
        stop_channel(i);
    }

    Mix_CloseAudio();
    initialized = false;
}

void sound_manager_t::load_formats() {
    if (!initialized) {
        return;
    }

    const int format_desc_max_chars = 4;
    const music_format formats[] = {{MIX_INIT_FLAC, "FLAC"},
                                    {MIX_INIT_MOD, "MOD"},
                                    {MIX_INIT_MP3, "MP3"},
                                    {MIX_INIT_OGG, "OGG"},
                                    {MIX_INIT_MID, "MIDI"},
                                    {MIX_INIT_OPUS, "Opus"}};

    const int max_num_formats = sizeof(formats) / sizeof(formats[0]);

    int all_flags = 0;
    for (int i = 0; i < max_num_formats; ++i) {
        all_flags |= formats[i].flag;
    }

    const int initialized_flags = Mix_Init(all_flags);
    if (initialized_flags == 0) {
        logs::error("Could not load any music formats: %s", Mix_GetError());
    } else {
        const char* seperator = ", ";
        const int seperator_length = static_cast<int>(strlen(seperator));
        const int max_format_length = format_desc_max_chars + seperator_length; // desc + seperator
        std::vector<char> data(max_num_formats * max_format_length + 1);
        char* buf = data.data();

        int buf_pos = 0;
        for (int i = 0; i < max_num_formats; ++i) {
            if (initialized_flags & formats[i].flag) {
                int desc_length = static_cast<int>(strlen(formats[i].desc));
                if (desc_length > format_desc_max_chars) {
                    desc_length = format_desc_max_chars;
                }

                memcpy(buf + buf_pos, formats[i].desc, desc_length);
                buf_pos += desc_length;
                memcpy(buf + buf_pos, seperator, seperator_length);
                buf_pos += seperator_length;
            }
        }
        if (buf_pos >= seperator_length) {
            // remove last seperator
            buf_pos -= seperator_length;
        }
        buf[buf_pos] = 0;

        logs::info("music formats initialized: %s (%i)", buf, initialized_flags);
    }
}

void sound_manager_t::unload_formats() {
    Mix_Quit();
}

bool sound_manager_t::is_channel_playing(int channel) {
    if (!initialized) {
        return false;
    }
    const channel_t& ch = _channels[channel];
    return ch.play_requested || (ch.chunk && Mix_Playing(channel));
}

void sound_manager_t::set_channel_panning(int channel, int left, int right) {
    Mix_SetPanning(channel, left, right);
}

void sound_manager_t::set_channel_pan(int channel, int left_pct, int right_pct) {
    if (!initialized) {
        return;
    }
    set_channel_panning(channel, calc_bound(left_pct, 0, 100) * 255 / 100, calc_bound(right_pct, 0, 100) * 255 / 100);
}

void sound_manager_t::set_channel_volume(int channel, int volume_pct) {
    if (!initialized) {
        return;
    }
    // Channel volume only: also scaling the chunk would apply the setting twice.
    Mix_Volume(channel, settings_volume_to_mixer(volume_pct));
}

bool sound_manager_t::play_file_on_channel(pcstr filename, int channel, int volume_pct) {
    if (!initialized) {
        return false;
    }

    stop_channel(channel);
    if (request_samples(channel, filename)) {
        channel_t& ch = _channels[channel];
        ch.volume = volume_pct;
        ch.panned = false;
        ch.play_requested = true;
        return true;
    }

    _channels[channel].chunk = load_chunk(filename, false);
    if (!_channels[channel].chunk) {
        return false;
    }

    set_channel_volume(channel, volume_pct);
    if (Mix_PlayChannelTimed(channel, (Mix_Chunk*)_channels[channel].chunk, 0, -1) < 0) {
        logs::warn("Sound: Mix_PlayChannel failed for '%s': %s", filename ? filename : "<null>", Mix_GetError());
        return false;
    }
    _channels[channel].playing = true;
    return true;
}

#ifdef __vita__
static void load_music_for_vita(const char* filename) {
    if (vita_music_data.buffer) {
        if (strcmp(filename, vita_music_data.filename) == 0)
            return;
        free(vita_music_data.buffer);
        vita_music_data.buffer = 0;
    }
    strncpy(vita_music_data.filename, filename, FILE_NAME_MAX - 1);
    char* resolved_filename = vita_prepend_path(filename);
    SceUID fd = sceIoOpen(resolved_filename, SCE_O_RDONLY, 0777);
    free(resolved_filename);
    if (fd < 0)
        return;
    vita_music_data.size = sceIoLseek(fd, 0, SCE_SEEK_END);
    sceIoLseek(fd, 0, SCE_SEEK_SET);
    vita_music_data.buffer = malloc(sizeof(char) * vita_music_data.size);
    sceIoRead(fd, vita_music_data.buffer, vita_music_data.size);
    sceIoClose(fd);
}
#endif

bool sound_manager_t::play_music(pcstr filename, int volume_pct, bool loop) {
    if (!initialized) {
        return false;
    }

    if (options.log) {
        logs::info("Sound: play music %s (volume %d%%)", filename ? filename : "<null>", volume_pct);
    }

    stop_music();
#ifdef __vita__
    load_music_for_vita(filename);
    if (!vita_music_data.buffer)
        return 0;

    SDL_RWops* sdl_music = SDL_RWFromMem(vita_music_data.buffer, vita_music_data.size);
    _music_player->music = Mix_LoadMUSType_RW(sdl_music, vfs::file_has_extension(filename, "mp3") ? MUS_MP3 : MUS_WAV, SDL_TRUE);
#else
    Mix_MusicType music_type = MUS_NONE;
    _music_player->current_music_data = load_music_data(filename, music_type);
    if (_music_player->current_music_data) {
        SDL_RWops* sdl_music = SDL_RWFromConstMem(_music_player->current_music_data->data(), _music_player->current_music_data->size());
        _music_player->music = Mix_LoadMUSType_RW(sdl_music, music_type, SDL_TRUE);
        // Native MP3 failed (mixer without MIX_INIT_MP3) — decode via lame to WAV.
        if (platform.is_android() && !_music_player->music && music_type == MUS_MP3) {
            lame_helper helper;
            vfs::reader decoded = helper.decode(filename);
            if (decoded) {
                _music_player->current_music_data = decoded;
                sdl_music = SDL_RWFromConstMem(decoded->data(), decoded->size());
                _music_player->music = Mix_LoadMUSType_RW(sdl_music, MUS_WAV, SDL_TRUE);
            }
        }
    } else {
        _music_player->music = nullptr;
    }
#endif
    if (!_music_player->music) {
        _music_player->current_music_data.reset();
        logs::warn("Error opening music file '%s'. Reason: %s", filename, Mix_GetError());
    } else {
        if (Mix_PlayMusic(_music_player->music, loop ? -1 : 1) == -1) {
            Mix_FreeMusic(_music_player->music);
            _music_player->music = nullptr;
            _music_player->current_music_data.reset();
            logs::warn("Error playing music file '%s'. Reason: %s", filename, Mix_GetError());
        } else {
            Mix_VolumeMusic(settings_volume_to_mixer(volume_pct));
        }
    }
    return !!_music_player->music;
}

// Runs on the main thread only. A missing chunk is decoded on a worker (pure file work); the
// Mix_* calls, the cache and the channel state stay here, picked up in poll_pending_chunks().
void sound_manager_t::request_channel(int channel) {
    channel_t& ch = _channels[channel];
    if (!ch.chunk && !ch.filename.empty()) {
        auto it = _music_player->cached_chunks.find(ch.filename.c_str());
        if (it != _music_player->cached_chunks.end()) {
            ch.chunk = chunk_from_reader(it->second);
        } else if (is_chunk_format(ch.filename)) {
            ch.play_requested = true;
            if (!ch.pending.valid()) {
                vfs::path filename = ch.filename;
                ch.pending = threading::task_pool().submit_task([filename] { return read_chunk_file(filename); });
            }
            return;
        } else {
            ch.chunk = load_chunk(ch.filename, true);
        }
    }

    start_channel(channel);
}

void sound_manager_t::play_channel(int channel, int volume_pct) {
    if (!initialized) {
        return;
    }

    channel_t& ch = _channels[channel];
    ch.volume = volume_pct;
    ch.panned = false;
    request_channel(channel);
}

void sound_manager_t::play_channel_panned(int channel, int volume_pct, int left_pct, int right_pct) {
    if (!initialized) {
        return;
    }

    channel_t& ch = _channels[channel];
    ch.left_pan = left_pct * 255 / 100;
    ch.right_pan = right_pct * 255 / 100;
    ch.volume = volume_pct;
    ch.panned = true;
    request_channel(channel);
}

void sound_manager_t::stop_music() {
    if (!initialized) {
        return;
    }

    if (!_music_player->music) {
        return;
    }

    Mix_HaltMusic();
    Mix_FreeMusic(_music_player->music);
    _music_player->music = nullptr;
    _music_player->current_music_data.reset();
}

void sound_manager_t::fade_out_music(int ms) {
    if (!initialized || !_music_player->music) {
        return;
    }
    Mix_FadeOutMusic(ms);
}

void sound_manager_t::stop_channel(int channel) {
    if (!initialized) {
        return;
    }

    channel_t* ch = &_channels[channel];
    ch->play_requested = false;
    ch->pending_samples = {};
    if (!ch->chunk) {
        return;
    }

    // Mix_HaltChannel returns only after the mixer has let go of the chunk.
    Mix_HaltChannel(channel);
    Mix_FreeChunk((Mix_Chunk*)ch->chunk);
    ch->chunk = 0;
    ch->samples.reset();
    ch->playing = false;
}

void sound_manager_t::stop_city_channel(int channel) {
    if (channel >= SOUND_CHANNEL_CITY_MIN && channel <= SOUND_CHANNEL_CITY_MAX) {
        stop_channel(channel);
    }
}

void sound_manager_t::stop_city_channels() {
    if (!initialized) {
        return;
    }
    for (int i = SOUND_CHANNEL_CITY_MIN; i <= SOUND_CHANNEL_CITY_MAX; i++) {
        stop_channel(i);
    }
}

void sound_video_stream_t::free_stream() {
#ifdef USE_SDL_AUDIOSTREAM
    if (use_audiostream) {
        if (stream) {
            SDL_FreeAudioStream(stream);
            stream = nullptr;
        }
        return;
    }
#endif // USE_SDL_AUDIOSTREAM

    if (buffer) {
        free(buffer);
        buffer = nullptr;
    }
}

bool sound_video_stream_t::create_stream(uint16_t src_format, uint8_t src_channels, int src_rate, uint16_t dst_format,
  uint8_t dst_channels, int dst_rate) {
    free_stream();
    bytes_written = 0;
    bytes_read = 0;
    bytes_per_second = dst_rate * dst_channels * (SDL_AUDIO_BITSIZE(dst_format) / 8);
    underrun_logs = 0;

#ifdef USE_SDL_AUDIOSTREAM
    if (use_audiostream) {
        stream = SDL_NewAudioStream(src_format, src_channels, src_rate, dst_format, dst_channels, dst_rate);
        return !!stream;
    }
#endif

    int result = SDL_BuildAudioCVT(&cvt, src_format, src_channels, src_rate, dst_format, dst_channels, dst_rate);
    if (result < 0) {
        return false;
    }

    // Allocate buffer large enough for 2 seconds of 16-bit audio
    buffer_size = dst_rate * dst_channels * 2 * 2;
    buffer = (unsigned char*)malloc(buffer_size);
    if (!buffer) {
        return false;
    }

    cur_read = 0;
    cur_write = 0;
    return true;
}

bool sound_video_stream_t::is_active() {
#ifdef USE_SDL_AUDIOSTREAM
    if (use_audiostream) {
        return !!stream;
    }
#endif
    return !!buffer;
}

bool sound_video_stream_t::put(uint8_t* audio_data, int len) {
    if (!audio_data || len <= 0 || !is_active()) {
        return 0;
    }

#ifdef USE_SDL_AUDIOSTREAM
    if (use_audiostream) {
        std::unique_lock<std::mutex> lock(mutex);
        int available_before = SDL_AudioStreamAvailable(stream);
        const bool put = SDL_AudioStreamPut(stream, audio_data, len) == 0;
        int available_after = SDL_AudioStreamAvailable(stream);
        lock.unlock();
        if (put && available_after > available_before) {
            bytes_written += (uint64_t)(available_after - available_before);
        }
        return put;
    }
#endif

    // Convert audio to SDL format
    cvt.buf = (Uint8*)malloc((size_t)(len * cvt.len_mult));
    if (!cvt.buf) {
        return false;
    }

    memcpy(cvt.buf, audio_data, len);
    cvt.len = len;
    SDL_ConvertAudio(&cvt);
    int converted_len = cvt.len_cvt;

    std::unique_lock<std::mutex> lock(mutex);
    const uint64_t buffered = bytes_written - bytes_read;
    const int free_bytes = (int)std::max<int64_t>(0, (int64_t)buffer_size - (int64_t)buffered);
    converted_len = std::min(converted_len, free_bytes);

    if (converted_len + cur_write <= buffer_size) {
        memcpy(&buffer[cur_write], cvt.buf, converted_len);
    } else {
        int end_len = buffer_size - cur_write;
        memcpy(&buffer[cur_write], cvt.buf, end_len);
        memcpy(buffer, &cvt.buf[end_len], converted_len - end_len);
    }
    cur_write = (cur_write + converted_len) % buffer_size;
    bytes_written += converted_len;
    lock.unlock();

    // Clean up
    free(cvt.buf);
    cvt.buf = 0;
    cvt.len = 0;

    return true;
}

int sound_video_stream_t::get(Uint8* dst, int len) {
    if (!dst || len <= 0 || !is_active()) {
        return 0;
    }

    std::lock_guard<std::mutex> lock(mutex);
#ifdef USE_SDL_AUDIOSTREAM
    if (use_audiostream) {
        int bytes_copied = SDL_AudioStreamGet(stream, dst, len);
        if (bytes_copied > 0) {
            bytes_read += bytes_copied;
        }
        return bytes_copied;
    }
#endif

    int bytes_copied = 0;
    if (cur_read < cur_write) {
        int bytes_available = cur_write - cur_read;
        int bytes_to_copy = bytes_available < len ? bytes_available : len;
        memcpy(dst, &buffer[cur_read], bytes_to_copy);
        bytes_copied = bytes_to_copy;
    } else {
        int bytes_available = buffer_size - cur_read;
        int bytes_to_copy = bytes_available < len ? bytes_available : len;
        memcpy(dst, &buffer[cur_read], bytes_to_copy);
        bytes_copied = bytes_to_copy;
        if (bytes_copied < len) {
            int second_part_len = len - bytes_copied;
            bytes_available = cur_write;
            bytes_to_copy = bytes_available < second_part_len ? bytes_available : second_part_len;
            memcpy(&dst[bytes_copied], buffer, bytes_to_copy);
            bytes_copied += bytes_to_copy;
        }
    }
    cur_read = (cur_read + bytes_copied) % buffer_size;
    bytes_read += bytes_copied;

    return bytes_copied;
}

uint64_t sound_video_stream_t::playback_micros() const {
    if (!bytes_per_second) {
        return 0;
    }
    return (bytes_read * 1000000ull) / bytes_per_second;
}

uint64_t sound_video_stream_t::buffered_micros() const {
    if (!bytes_per_second) {
        return 0;
    }

    uint64_t buffered = 0;
    if (bytes_written >= bytes_read) {
        buffered = bytes_written - bytes_read;
    }
    return (buffered * 1000000ull) / bytes_per_second;
}

void sound_video_stream_t::callback(void* dummy, Uint8* stream, int len) {
    int bytes_copied = sound_video_stream().get(stream, len);

    if (bytes_copied < len) {
        if (sound_video_stream().underrun_logs < 20) {
            logs::warn("BIK audio underrun: requested=%d copied=%d buffered_us=%llu played_us=%llu", len, bytes_copied,
              (unsigned long long)sound_video_stream().buffered_micros(),
              (unsigned long long)sound_video_stream().playback_micros());
            ++sound_video_stream().underrun_logs;
        }
        // end of stream, write silence
        memset(&stream[bytes_copied], 0, len - bytes_copied);
    }
}

void sound_video_stream_t::use_custom(int bitdepth, int num_channels, int rate, void* audio_data, int len) {
    // --nosound / failed mixer init: video may still play, but skip BIK audio path.
    if (!sound_manager().is_initialized()) {
        return;
    }

    SDL_AudioFormat sample_format;
    if (bitdepth == 8)
        sample_format = AUDIO_U8;
    else if (bitdepth == 16)
        sample_format = AUDIO_S16;
    else {
        logs::error("Custom music bitdepth not supported: %u", bitdepth);
        return;
    }
    int device_rate;
    Uint16 device_format;
    int device_channels;
    Mix_QuerySpec(&device_rate, &device_format, &device_channels);
    format = sample_format;

    int result = create_stream(sample_format, num_channels, rate, device_format, device_channels, device_rate);
    if (!result) {
        return;
    }

    write(audio_data, len);

    Mix_HookMusic(callback, 0);
}

void sound_video_stream_t::write(void* audio_data, int len) {
    if (!audio_data || len <= 0 || !is_active()) {
        return;
    }
    // Mix audio to sound effect volume
    Uint8* mix_buffer = (Uint8*)malloc(len);
    if (!mix_buffer)
        return;
    memset(mix_buffer, (format == AUDIO_U8) ? 128 : 0, len);
    SDL_MixAudioFormat(mix_buffer, (uint8_t*)audio_data, format, len,
      settings_volume_to_mixer(calc_bound(game_features::gameopt_sound_effects_volume.to_int(), 0, 100)));

    put(mix_buffer, len);
    free(mix_buffer);
}

void sound_video_stream_t::use_default() {
    if (!sound_manager().is_initialized()) {
        return;
    }

    Mix_HookMusic(0, 0);
    free_stream();
}

void sound_manager_t::update_channel(int channel, vfs::path filename) {
    if (filename.empty() || channel < 0 || channel >= SOUND_CHANNEL_MAX) {
        return;
    }

    if (options.log) {
        logs::info("Sound: register channel %d -> %s", channel, filename.c_str());
    }

    // --nosound: mixer is never initialized, so populating channel info is pointless.
    // --no-resource: the AUDIO/ tree is intentionally absent; skip the existence probe
    // to avoid spamming "cant find audio" for every entry in city_sounds.
    if (!options.enabled || !options.data_available) {
        return;
    }

    _channels_info[channel] = filename;
    vfs::path &original = _channels_info[channel];
    vfs::path audio_path("AUDIO/", _channels_info[channel]);

    if (!vfs::file_exists(audio_path)) {
        logs::info("Sound: cant find audio %s", audio_path.c_str());
        _channels_info[channel].clear();
    } else {
        original = vfs::content_path(audio_path);
        init_channel(channel, original);
    }
}

void ANK_PERMANENT_CALLBACK(event_sound_effect, ev) {
    if (sound_manager().log_event_sources()) {
        logs::info("[event] effect=%d sent from %s:%d", ev.effect, ev.source_file, ev.source_line);
    }
    sound_manager().on_sound_effect(ev);
}

void ANK_PERMANENT_CALLBACK(event_sound_track, ev) {
    if (sound_manager().log_event_sources()) {
        logs::info("[event] track=%s sent from %s:%d", ev.track.c_str(), ev.source_file, ev.source_line);
    }
    sound_music().on_sound_track(ev);
}

void ANK_PERMANENT_CALLBACK(event_sound_speech, ev) {
    if (sound_manager().log_event_sources()) {
        logs::info("[event] speech=%s sent from %s:%d", ev.path.c_str(), ev.source_file, ev.source_line);
    }
    sound_speech().play_file(ev.path);
}

void ANK_PERMANENT_CALLBACK(event_music_update, ev) {
    sound_music().update(ev.force);
}

const e_sound_effect_tokens_t ANK_CONFIG_ENUM(e_sound_effect_tokens);

struct sound_effect_file_t {
    e_sound_effect effect;
    xstring file;
};
ANK_CONFIG_STRUCT(sound_effect_file_t, effect, file)
using sound_effect_files_t = svector<sound_effect_file_t, 32>;
static das_config_table_of<sound_effect_files_t> sound_effect_files_table("sound_effect_files");

void ANK_REGISTER_CONFIG_ITERATOR(config_load_sound_effects) {
    sound_effect_files_t files;
    sound_effect_files_table.load(sound_effect_files_table.name, files);
    sound_manager().clear_effect_files();
    for (const sound_effect_file_t& sound : files) {
        sound_manager().set_effect_file(sound.effect, sound.file);
    }
}

bool sound_manager_t::log_events() const {
    return options.log_events;
}

bool sound_manager_t::log_event_sources() const {
    return options.log_event_sources;
}

bool sound_manager_t::data_available() const {
    return options.data_available;
}

void sound_manager_t::clear_effect_files() {
    _effect_files.fill({});
}

void sound_manager_t::set_effect_file(int effect, xstring file) {
    if (effect >= 0 && effect < (int)_effect_files.size()) {
        _effect_files[effect] = {file, {}, false};
    }
}

// Probed once, like OG binding its wavs at start-up (effect.c); a missing file stays silent (-1 in OG).
const vfs::path& sound_manager_t::og_sample_path(og_sample_t& sample) {
    if (!sample.probed) {
        sample.probed = true;
        sample.resolved = audio_file_path(sample.file);
    }
    return sample.resolved;
}

// Miles plays a sample on any free handle; a channel that already holds the file saves a reload.
// OG gives every effect one fixed channel (sound_play.c:46): playing it again restarts that channel,
// so a burst of collapses is one explosion, not a stack of them.
int sound_manager_t::pick_effect_channel(const vfs::path& filename) {
    if (!filename.empty()) {
        for (int c = SOUND_CHANNEL_EFFECTS_MIN; c <= SOUND_CHANNEL_EFFECTS_MAX; c++) {
            if (_channels[c].filename == filename) {
                return c;
            }
        }
    }

    for (int c = SOUND_CHANNEL_EFFECTS_MIN; c <= SOUND_CHANNEL_EFFECTS_MAX; c++) {
        if (!is_channel_playing(c)) {
            return c;
        }
    }
    return -1;
}

int sound_manager_t::play_effect(int effect) {
    if (!game_features::gameopt_sound_effects_enabled.to_bool()) {
        return -1;
    }

    og_sample_t* sample = (effect >= 0 && effect < (int)_effect_files.size()) ? &_effect_files[effect] : nullptr;

    const bool log = log_events();
    if (!sample || sample->file.empty()) {
        if (log) {
            logs::info("[sound] effect %d -> silent", effect);
        }
        return -1;
    }

    const vfs::path& path = og_sample_path(*sample);
    const int channel = pick_effect_channel(path);
    if (log) {
        logs::info("[sound] effect %d -> %s channel %d", effect, sample->file.c_str(), channel);
    }

    if (!initialized || path.empty() || channel < 0) {
        return channel;
    }

    init_channel(channel, path);
    play_channel(channel, calc_bound(game_features::gameopt_sound_effects_volume.to_int(), 0, 100));
    return channel;
}

vfs::path sound_manager_t::audio_file_path(const xstring& file) const {
    if (!initialized || !data_available() || file.empty()) {
        return {};
    }
    vfs::path audio_path("AUDIO/", file.c_str());
    return vfs::file_exists(audio_path) ? vfs::content_path(audio_path) : vfs::path{};
}

int sound_manager_t::free_effect_channel(const vfs::path& filename) {
    int free_channel = -1;
    for (int c = SOUND_CHANNEL_EFFECTS_MIN; c <= SOUND_CHANNEL_EFFECTS_MAX; c++) {
        const bool playing = is_channel_playing(c);
        if (!filename.empty() && _channels[c].filename == filename) {
            if (playing) {
                return -1;
            }
            return c;
        }
        if (!playing && free_channel < 0) {
            free_channel = c;
        }
    }
    return free_channel;
}

void sound_manager_t::play_effect_panned(int channel, const vfs::path& filename, int volume_pct, int left_pct,
  int right_pct) {
    init_channel(channel, filename);
    play_channel_panned(channel, volume_pct, left_pct, right_pct);
}
