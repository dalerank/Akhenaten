#include "das/das_program_cache.h"

#include "core/log.h"
#include "platform/platform.h"
#include "platform/program_path.h"
#include "platform/version.hpp"

#include <chrono>
#include <fstream>
#include <system_error>

namespace fs = std::filesystem;

uint64_t das_program_cache::build_id() {
    static const uint64_t id = [] {
        std::error_code ec;
        const fs::path program = platform_program_path();
        const auto size = fs::file_size(program, ec);
        const auto written = (int64_t)fs::last_write_time(program, ec).time_since_epoch().count();
        const std::string text
          = std::string(get_version().c_str()) + "|" + std::to_string(size) + "|" + std::to_string(written);
        return das::hash_block64((const uint8_t*)text.data(), text.size());
    }();
    return id;
}

bool das_program_cache::read_file() {
    std::ifstream in(file, std::ios::binary);
    header_t header;
    if (!in.read((char*)&header, sizeof(header)) || header.build != build_id()) {
        return false;
    }
    std::error_code ec;
    if (fs::file_size(file, ec) != sizeof(header) + header.size || ec) {
        return false;
    }
    stored.buffer.resize((size_t)header.size);
    if (!in.read((char*)stored.buffer.data(), (std::streamsize)header.size)) {
        return false;
    }
    return das::hash_block64(stored.buffer.data(), stored.buffer.size()) == header.checksum;
}

bool das_program_cache::write_file() {
    header_t header;
    header.build = build_id();
    header.size = fresh.buffer.size();
    header.checksum = das::hash_block64(fresh.buffer.data(), fresh.buffer.size());

    std::error_code ec;
    fs::create_directories(file.parent_path(), ec);
    fs::path part = file;
    part += "." + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()) + ".tmp";
    {
        std::ofstream out(part, std::ios::binary | std::ios::trunc);
        out.write((const char*)&header, sizeof(header));
        out.write((const char*)fresh.buffer.data(), (std::streamsize)fresh.buffer.size());
        if (!out.flush()) {
            ec = std::make_error_code(std::errc::io_error);
        }
    }
    if (!ec) {
        fs::rename(part, file, ec);
    }
    if (ec) {
        std::error_code ignored;
        fs::remove(part, ignored);
        return false;
    }
    return true;
}

void das_program_cache::open(pcstr script) {
    file = fs::u8path(platform.user_directory()) / "das_cache" / fs::path(script).stem();
    file += ".bin";

    das::daScriptEnvironment& env = *das::daScriptEnvironment::getBound();
    if (read_file()) {
        reader = std::make_unique<das::AstSerializer>(&stored, false);
        reader->quietCache = true;
        env.serializer_read = reader.get();
    }
    writer = std::make_unique<das::AstSerializer>(&fresh, true);
    writer->quietCache = true;
    env.serializer_write = writer.get();
}

void das_program_cache::close() {
    if (!writer) {
        return;
    }
    das::daScriptEnvironment& env = *das::daScriptEnvironment::getBound();
    env.serializer_read = nullptr;
    env.serializer_write = nullptr;

    state = "no cache";
    if (reader) {
        state = std::to_string(reader->servedModules) + " modules from the cache";
        if (!reader->cutoffReason.empty()) {
            state += std::string(", ") + reader->cutoffFile.c_str() + ": " + reader->cutoffReason.c_str();
        }
        reader->moduleLibrary = nullptr;
        reader->collectFileInfo(file_infos);
        reader.reset();
        stored = {};
    }

    writer->moduleLibrary = nullptr;
    writer.reset();
    fresh.flush();
    if (!fresh.buffer.empty()) {
        state += write_file() ? ", cache written" : ", cache could not be written";
        fresh = {};
    }
}
