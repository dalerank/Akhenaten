#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "core/base64.h"
#include "core/frame_hooks.h"
#include "core/log.h"
#include "core/thread_pools.h"
#include "das/das_windows.h"
#include "graphics/elements/ui.h"
#include "graphics/screenshot.h"
#include "net/http_client.h"
#include "platform/platform.h"

#include <cstdio>
#include <string>
#include <utility>
#include <vector>

MAKE_TYPE_FACTORY(Window, ui::widget);

static constexpr const char* private_natives_module = "private_natives";

namespace {

    struct json_object_text {
        struct field {
            std::string name;
            std::string text;
        };
        std::vector<field> fields;

        std::string str() const {
            size_t size = 2;
            for (const field& f : fields) {
                size += f.name.size() + f.text.size() + f.text.size() / 16 + 6;
            }
            std::string out = "{";
            out.reserve(size);
            for (const field& f : fields) {
                out += out.size() > 1 ? ",\"" : "\"";
                add_escaped(out, f.name);
                out += "\":\"";
                add_escaped(out, f.text);
                out += '"';
            }
            out += '}';
            return out;
        }

        static void add_escaped(std::string& out, const std::string& text) {
            for (const char letter : text) {
                switch (letter) {
                case '"':
                    out += "\\\"";
                    break;
                case '\\':
                    out += "\\\\";
                    break;
                case '\n':
                    out += "\\n";
                    break;
                case '\r':
                    out += "\\r";
                    break;
                case '\t':
                    out += "\\t";
                    break;
                default:
                    if ((unsigned char)letter < 0x20) {
                        char code[8];
                        snprintf(code, sizeof(code), "\\u%04x", (unsigned)letter);
                        out += code;
                    } else {
                        out += letter;
                    }
                    break;
                }
            }
        }
    };

    struct das_private_bindings {
        using das_fields = das::TArray<std::pair<char*, char*>>;

        static char* new_text(const std::string& text, das::Context* ctx, das::LineInfoArg* at) {
            return text.empty() ? nullptr : ctx->allocateString(text.c_str(), (uint32_t)text.size(), at);
        }

        static void post_json(const ui::widget& w, const char* url, const das_fields& fields, int32_t timeout_sec,
          const char* answer) {
            json_object_text object;
            for (uint32_t i = 0; i < fields.size; i++) {
                const auto& [name, text] = ((const std::pair<char*, char*>*)fields.data)[i];
                object.fields.push_back({name ? name : "", text ? text : ""});
            }
            threading::rpc_pool().detach_task([object = std::move(object), url = std::string(url ? url : ""),
                                                section = w.section_name, on_answer = xstring(answer), timeout_sec] {
                const http_post_result result = http_post(url.c_str(), object.str(), "application/json", timeout_sec);
                const int32_t status = (int32_t)result.http_code;
                const xstring error(result.error.c_str());
                frame_events().on_frame_end.add([section, on_answer, status, error] {
                    das_windows().send(section, on_answer, {{"status", status}, {"error", error}});
                });
            });
        }

        static void open_url(const char* url) { platform.open_url(url ? url : ""); }

        static char* log_file_tail(int32_t max_bytes, das::Context* ctx, das::LineInfoArg* at) {
            return new_text(logs::file_tail(max_bytes > 0 ? (size_t)max_bytes : 0), ctx, at);
        }

        static char* screen_png(int32_t max_bytes, das::Context* ctx, das::LineInfoArg* at) {
            const std::string image = graphics_display_png();
            return image.size() <= (size_t)max_bytes ? new_text(base64_encode(image), ctx, at) : nullptr;
        }
    };

} // namespace

class Module_AkhenatenPrivate : public das::Module {
public:
    Module_AkhenatenPrivate() : Module(private_natives_module) {}

    bool initDependencies() override {
        if (initialized) {
            return true;
        }
        das::Module* game = Module::require("akhenaten");
        if (!game || !game->initDependencies()) {
            return false;
        }
        initialized = true;

        using namespace das;
        using B = das_private_bindings;
        ModuleLibrary lib(this);
        lib.addBuiltInModule();
        addBuiltinDependency(lib, game);
        addExtern<DAS_BIND_FUN(http_supported)>(*this, lib, "http_supported", SideEffects::accessExternal,
          "http_supported");
        addExtern<DAS_BIND_FUN(B::post_json)>(*this, lib, "post_json", SideEffects::worstDefault, "B::post_json")
          ->args({"w", "url", "fields", "timeout_sec", "answer"});
        addExtern<DAS_BIND_FUN(B::open_url)>(*this, lib, "platform_open_url", SideEffects::worstDefault, "B::open_url")
          ->args({"url"});
        addExtern<DAS_BIND_FUN(B::log_file_tail)>(*this, lib, "log_file_tail", SideEffects::worstDefault,
          "B::log_file_tail")
          ->args({"max_bytes", "context", "at"});
        addExtern<DAS_BIND_FUN(B::screen_png)>(*this, lib, "screen_png", SideEffects::worstDefault, "B::screen_png")
          ->args({"max_bytes", "context", "at"});
        return true;
    }

private:
    bool initialized = false;
};
REGISTER_MODULE(Module_AkhenatenPrivate);
