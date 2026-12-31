#include "daScript/daScript.h"

#include "core/log.h"
#include "core/xstring.h"
#include "das/das_types.h"
#include "game/simulation.h"
#include "io/chunk_serializer.h"

#include <cstdint>
#include <unordered_map>
#include <vector>

namespace {

    class das_saved_state : public sim_system, public io_chunk {
    public:
        explicit das_saved_state(const xstring& section) : io_chunk(section.c_str(), optional), _section(section) {}

        const char* name() const override { return _section.c_str(); }
        void on_reset() override { _bytes = _initial; }
        void load_defaults() override { on_reset(); }
        void push_save_sections() override { g_chunk_io.push_chunk((int)_bytes.size(), false, name(), this); }

        static std::unordered_map<xstring, das_saved_state>& all() {
            static std::unordered_map<xstring, das_saved_state> states;
            return states;
        }

        static void add(const char* section, const void* initial, int32_t size) {
            const auto [it, added] = all().try_emplace(section, section);
            das_saved_state& state = it->second;
            state._initial.assign((const uint8_t*)initial, (const uint8_t*)initial + size);
            if (state._bytes.size() != state._initial.size()) {
                state.on_reset();
            }
            if (added) {
                g_simulation.register_system(&state);
            }
        }

        static void* bytes(const char* section, int32_t size) {
            const auto it = all().find(section);
            if (it == all().end() || it->second._bytes.size() != (size_t)size) {
                logs::error("[das] no saved state %s of %d bytes", section, size);
                return nullptr;
            }
            return it->second._bytes.data();
        }

    protected:
        void bind_data() override { bind(BIND_SIGNATURE_RAW, _bytes.data(), _bytes.size()); }

    private:
        xstring _section;
        std::vector<uint8_t> _initial;
        std::vector<uint8_t> _bytes;
    };

    struct das_kept_state {
        static std::unordered_map<xstring, std::vector<uint8_t>>& all() {
            static std::unordered_map<xstring, std::vector<uint8_t>> states;
            return states;
        }

        static void add(const char* name, const void* initial, int32_t size) {
            std::vector<uint8_t>& state = all()[name];
            if (state.size() != (size_t)size) {
                state.assign((const uint8_t*)initial, (const uint8_t*)initial + size);
            }
        }

        static void* bytes(const char* name, int32_t size) {
            const auto it = all().find(name);
            if (it == all().end() || it->second.size() != (size_t)size) {
                logs::error("[das] no kept state %s of %d bytes", name, size);
                return nullptr;
            }
            return it->second.data();
        }
    };

} // namespace

void das_bind_saved_state(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_saved_state;
    addExtern<DAS_BIND_FUN(B::add)>(module, lib, "add_saved_state", SideEffects::modifyExternal, "B::add")
      ->args({"section", "initial", "size"});
    addExtern<DAS_BIND_FUN(B::bytes)>(module, lib, "saved_state_bytes", SideEffects::modifyExternal, "B::bytes")
      ->args({"section", "size"});

    using K = das_kept_state;
    addExtern<DAS_BIND_FUN(K::add)>(module, lib, "add_kept_state", SideEffects::modifyExternal, "K::add")
      ->args({"name", "initial", "size"});
    addExtern<DAS_BIND_FUN(K::bytes)>(module, lib, "kept_state_bytes", SideEffects::modifyExternal, "K::bytes")
      ->args({"name", "size"});
}
