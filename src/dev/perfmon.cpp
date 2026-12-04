#include "platform/platform.h"

#ifndef GAME_PLATFORM_ANDROID

#include "app/app.h"
#include "core/xvalue.h"
#include "dev/perfmon_nanoprofiler.h"
#include "dev/perfmon_widget.h"
#include "core/frame_hooks.h"
#include "game/game_events.h"
#include "graphics/render_stats.h"
#include "graphics/residency_atlas.h"
#include "input/keys.h"
#include "js/js.h"
#include "core/log.h"
#include "platform/renderer.h"
#include "widget/debug_console.h"

#include "imgui.h"


struct game_perfmon_t {
    Perfmon::PerfmonWidget widget;
    bool metrics_registered = false;
    bool visible = false;
    double game_update_ms = 0.0;
    double draw_ms = 0.0;

    void ensure_metrics();
    void set_phase_ms(double update_ms, double draw_phase_ms);
    void draw();
};

void game_perfmon_t::ensure_metrics() {
    if (metrics_registered) {
        return;
    }
    metrics_registered = true;

    Perfmon::PerfMetricSettings frameSettings;
    frameSettings.goodValue = 12.0;
    frameSettings.badValue = 33.0;

    widget.RegisterMetric(Perfmon::Metric(
        "Frame (ImGui dt, ms)",
        []() -> double {
            float dt = ImGui::GetIO().DeltaTime;
            return dt > 1e-6 ? (double)(dt * 1000.0f) : 0.0;
        },
        frameSettings,
        { 8.0, 16.0, 33.0, 50.0, 100.0 }));

    Perfmon::PerfMetricSettings phaseSettings;
    phaseSettings.goodValue = 8.0;
    phaseSettings.badValue = 24.0;

    widget.RegisterMetric(Perfmon::Metric(
        "game.update (ms)",
        []() { return xvalue<game_perfmon_t>::ref().game_update_ms; },
        phaseSettings,
        { 4.0, 8.0, 16.0, 33.0, 66.0 }));

    widget.RegisterMetric(Perfmon::Metric(
        "draw phase (ms)",
        []() { return xvalue<game_perfmon_t>::ref().draw_ms; },
        phaseSettings,
        { 4.0, 8.0, 16.0, 33.0, 66.0 }));

    Perfmon::PerfMetricSettings memSettings;
    memSettings.goodValue = 4.0;
    memSettings.badValue = 48.0;

    widget.RegisterMetric(Perfmon::Metric(
        "mujs heap (MB, main alloc)",
        []() -> double {
            constexpr double kInv = 1.0 / (1024.0 * 1024.0);
            return (double)js_mujs_heap_bytes() * kInv;
        },
        memSettings,
        { 1.0, 4.0, 8.0, 16.0, 32.0, 64.0 }));

    Perfmon::PerfMetricSettings atlasFillSettings;
    atlasFillSettings.goodValue = 25.0;
    atlasFillSettings.badValue = 90.0;

    widget.RegisterMetric(Perfmon::Metric(
        "residency atlas fill (%)",
        []() { return res_atlas::fill_percent(); },
        atlasFillSettings,
        { 10.0, 25.0, 50.0, 75.0, 100.0 }));

    Perfmon::PerfMetricSettings atlasTimeSettings;
    atlasTimeSettings.goodValue = 0.5;
    atlasTimeSettings.badValue = 4.0;

    widget.RegisterMetric(Perfmon::Metric(
        "residency atlas pack+blit (ms)",
        []() { return res_atlas::frame_time_ms(); },
        atlasTimeSettings,
        { 0.25, 0.5, 1.0, 2.0, 4.0, 8.0 }));

    Perfmon::PerfMetricSettings drawCountSettings;
    drawCountSettings.goodValue = 200.0;
    drawCountSettings.badValue = 3000.0;

    widget.RegisterMetric(
      Perfmon::Metric("sprite draws / frame", []() { return (double)render_stats::last_frame().draws; },
        drawCountSettings, {500.0, 1000.0, 2000.0, 4000.0, 8000.0}));

    widget.RegisterMetric(
      Perfmon::Metric("est. batches / frame", []() { return (double)render_stats::last_frame().batches; },
        drawCountSettings, {50.0, 200.0, 500.0, 1000.0, 4000.0}));

    widget.RegisterMetric(
      Perfmon::Metric("sprite list flushes / frame", []() { return (double)render_stats::last_frame().flushes; },
        drawCountSettings, {50.0, 200.0, 500.0, 1000.0, 4000.0}));

    widget.RegisterMetric(Perfmon::Metric("window draws outside commands / frame",
      []() { return (double)render_stats::last_frame().window_immediate; }, drawCountSettings,
      {1.0, 10.0, 100.0, 1000.0}));

    widget.RegisterMetric(
      Perfmon::Metric("texture switches / frame", []() { return (double)render_stats::last_frame().texture_switches; },
        drawCountSettings, {50.0, 200.0, 500.0, 1000.0, 4000.0}));

    widget.RegisterMetric(
      Perfmon::Metric("blend switches / frame", []() { return (double)render_stats::last_frame().blend_switches; },
        drawCountSettings, {10.0, 50.0, 200.0, 1000.0}));

    Perfmon::PerfMetricSettings phaseTimeSettings;
    phaseTimeSettings.goodValue = 1.0;
    phaseTimeSettings.badValue = 8.0;

    for (int p = 0; p < render_stats::phase_count; ++p) {
        const std::string name
          = std::string("frame part ") + render_stats::phase_name((render_stats::e_phase)p) + " (ms)";
        widget.RegisterMetric(Perfmon::Metric(name, [p]() { return render_stats::last_frame().phase_ms[p]; },
          phaseTimeSettings, {0.25, 0.5, 1.0, 2.0, 4.0, 8.0, 16.0}));
    }
}

void game_perfmon_t::set_phase_ms(double update_ms, double draw_phase_ms) {
    game_update_ms = update_ms;
    draw_ms = draw_phase_ms;
}

void game_perfmon_t::draw() {
    if (!visible) {
        return;
    }

    ensure_metrics();

    ImGuiIO &io = ImGui::GetIO();
    widget.Update(io.DeltaTime);

    ImGui::SetNextWindowSize(ImVec2(520, 400), ImGuiCond_FirstUseEver);
    if (ImGui::Begin("Performance##perfmon", &visible)) {
        widget.DrawGUI();
    }
    ImGui::End();
}

void ANK_REGISTER_APPLICATION_MODULE(register_perfmon_module) {
    auto &module = xvalue<game_perfmon_t>::ref();
    frame_events().on_frame_phase_ms.add(
      [&module](double game_update_ms, double draw_ms) { module.set_phase_ms(game_update_ms, draw_ms); });
    frame_events().on_debug_ui_draw.add([&module]() { module.draw(); });
    frame_events().on_serial_part.add([]() { Perfmon::NanoProfiler::Clear(); });

    events::subscribe_permanent([&module](event_debug_hotkey ev) {
        if (ev.key == KEY_F4) {
            module.visible = true;
        }
    });

    bind_debug_command("perfmon", [&module](console_args &, console_output &out) {
        module.visible = !module.visible;
        out.println(module.visible ? "perfmon on" : "perfmon off");
    });

    bind_debug_command("render_stats", [](console_args& args, console_output& out) {
        const bstring128 tag = args.next_str();
        render_stats::frame_t avg;
        const uint32_t frames = render_stats::take_average(avg);
        bstring512 line;
        line.printf("render_stats[%s] renderer=%s atlas=%s frames=%u draws=%u resident=%u batches=%u flushes=%u tex_switches=%u "
                    "blend_switches=%u frame_ms=%.2f draw_ms=%.2f present_ms=%.2f atlas_fill=%.2f%%",
          tag.c_str(), get_video_driver().c_str(), res_atlas::render_enabled() ? "on" : "off", frames, avg.draws,
          avg.resident, avg.batches, avg.flushes, avg.texture_switches, avg.blend_switches, avg.frame_ms, avg.draw_ms,
          avg.present_ms, res_atlas::fill_percent());
        logs::info("%s", line.c_str());
        out.println(line.c_str());

        const double* ms = avg.phase_ms;
        double parts_ms = 0.0;
        for (int p = 0; p < render_stats::phase_count; ++p) {
            parts_ms += ms[p];
        }
        line.printf(
          "render_stats[%s] parts_ms update=%.2f record=%.2f merge=%.2f sort=%.2f execute=%.2f ui=%.2f device=%.2f "
          "atlas=%.2f present=%.2f other=%.2f",
          tag.c_str(), ms[render_stats::phase_update], ms[render_stats::phase_record], ms[render_stats::phase_merge],
          ms[render_stats::phase_sort], ms[render_stats::phase_execute], ms[render_stats::phase_ui],
          ms[render_stats::phase_device], ms[render_stats::phase_atlas], ms[render_stats::phase_present],
          avg.draw_ms + avg.present_ms - parts_ms);
        logs::info("%s", line.c_str());
        out.println(line.c_str());
    });
}

#endif // !GAME_PLATFORM_ANDROID
