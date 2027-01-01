#include "das/das_mcp.h"

#include "daScript/daScript.h"

#include "app/game.h"
#include "building/construction/build_planner.h"
#include "building/construction/clear.h"
#include "city/city_finance.h"
#include "cmrc/cmrc.hpp"
#include "core/base64.h"
#include "core/console_io.h"
#include "core/log.h"
#include "das/das_script.h"
#include "das/das_types.h"
#include "das/das_vm.h"
#include "editor/editor.h"
#include "game/session.h"
#include "graphics/screenshot.h"
#include "grid/grid.h"
#include "platform/arguments.h"
#include "scenario/scenario.h"
#include "widget/debug_console.h"

#include <algorithm>
#include <string>
#include <string_view>

CMRC_DECLARE(akhenaten_das);

static constexpr const char* mcp_main_file = "mcp";
static constexpr const char* mcp_network_file = "daslib/network.das";
static constexpr const char* mcp_natives_module = "mcp_natives";

namespace {

    struct text_console_output : public console_output {
        std::string text;

        void write(pcstr part, size_t length) override {
            for (char letter : std::string_view(part, length)) {
                if (letter == '\x1b') {
                    in_color_code = true;
                } else if (!in_color_code) {
                    text += letter;
                } else if (letter == 'm') {
                    in_color_code = false;
                }
            }
        }

    private:
        bool in_color_code = false;
    };

    struct das_mcp_bindings {
        static int32_t run_ticks(int32_t count, int32_t limit_ms) {
            const auto start = das_clock::now();
            int done = 0;
            while (
              done < count && game_session().active && !editor_is_active() && das_script::ms_since(start) < limit_ms) {
                game.run_tick();
                done++;
            }
            return done;
        }

        static char* build(e_building_type kind, das::int2 from, das::int2 to, das::Context* ctx,
          das::LineInfoArg* at) {
            const xstring problem = place(kind, tile2i(from.x, from.y), tile2i(to.x, to.y));
            return problem.empty() ? nullptr : ctx->allocateString(problem.c_str(), (uint32_t)problem.size(), at);
        }

        static xstring place(e_building_type kind, tile2i from, tile2i to) {
            build_planner& planner = city_planner();
            if (planner.in_progress) {
                return "the player is placing a building now";
            }
            if (!scenario().building_allowed(kind)) {
                return "it may not be built in this mission now";
            }
            if (kind != BUILDING_CLEAR_LAND && city_finance().is_out_of_money()) {
                return "#out_of_credit";
            }
            const e_building_type tool_of_player = planner.build_type;
            planner.setup_build(kind);
            const bool is_tool = planner.build_type == kind;
            const bool placed = is_tool && drag(planner, from, to);
            const xstring warning = planner.warning();
            planner.setup_build(tool_of_player);
            if (placed) {
                return {};
            }
            return !is_tool          ? xstring("it is a menu, not a building")
                   : warning.empty() ? xstring("the place is not free or not fit for it")
                                     : warning;
        }

        static bool drag(build_planner& planner, tile2i from, tile2i to) {
            planner.update(from);
            if (!planner.draggable() && planner.can_be_placed() != CAN_PLACE) {
                return false;
            }
            const int treasury = city_finance().treasury();
            planner.last_created_building = nullptr;
            planner.construction_start(from);
            if (!planner.in_progress) {
                return false;
            }
            const bool clears = planner.build_type == BUILDING_CLEAR_LAND;
            const int cleared = clears ? building_construction_clear_land(true, from, to) : 0;
            planner.construction_update(planner.draggable() ? to : from);
            planner.construction_finalize();
            planner.validate_last_created();
            return cleared > 0 || planner.last_created_building || city_finance().treasury() != treasury;
        }

        static bool on_map(const tile2i& tile) {
            return map_grid_is_inside(tile, 1) && map_grid_inside_map_area(tile.grid_offset(), 0);
        }

        static char* console_run(const char* line, das::Context* ctx, das::LineInfoArg* at) {
            text_console_output out;
            run_debug_command(line, out);
            return ctx->allocateString(out.text.c_str(), (uint32_t)out.text.size(), at);
        }

        static char* screen_png(das::Context* ctx, das::LineInfoArg* at) {
            const std::string image = base64_encode(graphics_display_png());
            return image.empty() ? nullptr : ctx->allocateString(image.c_str(), (uint32_t)image.size(), at);
        }
    };

} // namespace

class Module_AkhenatenMcp : public das::Module {
public:
    Module_AkhenatenMcp() : Module(mcp_natives_module) {}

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
        using B = das_mcp_bindings;
        ModuleLibrary lib(this);
        lib.addBuiltInModule();
        addBuiltinDependency(lib, game);
        addExtern<DAS_BIND_FUN(B::run_ticks)>(*this, lib, "run_ticks", SideEffects::worstDefault, "B::run_ticks")
          ->args({"count", "limit_ms"});
        addExtern<DAS_BIND_FUN(B::build)>(*this, lib, "build", SideEffects::worstDefault, "B::build")
          ->args({"kind", "from", "to", "context", "at"});
        addExtern<DAS_BIND_FUN(B::on_map)>(*this, lib, "on_map", SideEffects::accessExternal, "B::on_map")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(B::console_run)>(*this, lib, "console_run", SideEffects::worstDefault, "B::console_run")
          ->args({"line", "context", "at"});
        addExtern<DAS_BIND_FUN(B::screen_png)>(*this, lib, "screen_png", SideEffects::worstDefault, "B::screen_png")
          ->args({"context", "at"});
        return true;
    }

private:
    bool initialized = false;
};
REGISTER_MODULE(Module_AkhenatenMcp);

struct das_mcp_program {
    std::unique_ptr<das_script> script;
    das::SimFunction* frame = nullptr;
    das::SimFunction* failed = nullptr;
    das::SimFunction* stop = nullptr;
    char* server = nullptr;

    ~das_mcp_program() {
        if (server) {
            call(stop);
            script->context().removeGcRoot(&server);
        }
    }

    das::SimFunction* find(const char* name) {
        das::SimFunction* function = script->context().findFunction(name);
        if (!function) {
            logs::error("[mcp] %s.das has no function %s", mcp_main_file, name);
        }
        return function;
    }

    bool start(int port, const xstring& token) {
        script = das_vm().open_file(mcp_main_file, true);
        if (!script) {
            return false;
        }
        das::SimFunction* create = find("mcp_start");
        frame = find("mcp_frame");
        failed = find("mcp_failed");
        stop = find("mcp_stop");
        if (!create || !frame || !failed || !stop) {
            return false;
        }
        vec4f args[2] = {das::cast<int32_t>::from(port), das::cast<const char*>::from(token.c_str())};
        const vec4f result = script->context().evalWithCatch(create, args);
        if (!take_error().empty()) {
            return false;
        }
        server = das::cast<char*>::to(result);
        if (server) {
            script->context().addGcRoot(&server, create->debugInfo->result);
        }
        return server != nullptr;
    }

    void update() {
        const std::string error = call(frame);
        if (!error.empty()) {
            call(failed, error.c_str());
        }
        script->context().collectHeapIfMostlyFree();
    }

    std::string call(das::SimFunction* function, const char* text = nullptr) {
        vec4f args[2] = {das::cast<char*>::from(server), das::cast<const char*>::from(text)};
        script->context().evalWithCatch(function, args);
        return take_error();
    }

    std::string take_error() {
        das::Context& ctx = script->context();
        const char* exception = ctx.getException();
        if (!exception) {
            return {};
        }
        const std::string error = std::string(exception) + " at " + ctx.exceptionAt.describe().c_str();
        logs::error("[mcp] %s", error.c_str());
        ctx.clearException();
        return error;
    }
};

das_mcp_t::das_mcp_t() = default;
das_mcp_t::~das_mcp_t() = default;

das_mcp_t& das_mcp() {
    static das_mcp_t instance;
    return instance;
}

bool das_mcp_t::available() {
    return cmrc::akhenaten_das::get_filesystem().is_file(mcp_network_file);
}

void das_mcp_t::update() {
    if (wanted != is_on()) {
        wanted = wanted && available();
        program.reset();
        if (wanted) {
            program = std::make_unique<das_mcp_program>();
            wanted = program->start(g_args.get_mcp_port(), g_args.get_mcp_token());
            if (!wanted) {
                program.reset();
            }
        }
    }
    if (program) {
        program->update();
    }
}

void das_mcp_t::shutdown() {
    wanted = false;
    program.reset();
}
