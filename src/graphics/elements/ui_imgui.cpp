#include "graphics/elements/ui_imgui.h"

#include "core/log.h"
#include "graphics/color.h"
#include "graphics/render_device.h"
#include "graphics/screen.h"
#include "graphics/window.h"
#include "input/mouse.h"

#include "imgui.h"
#include "imgui_internal.h"

#include <algorithm>
#include <cfloat>
#include <cstdint>
#include <cstring>
#include <functional>
#include <vector>

namespace ui {

    namespace {

        ImTextureID material_texture_id(size_t index) {
            return (ImTextureID)((index << 1) | 1);
        }

        bool is_material_texture_id(ImTextureID id) {
            return (id & 1) != 0;
        }

        size_t material_index(ImTextureID id) {
            return (size_t)(id >> 1);
        }

        color rgba_to_color(const unsigned char* p) {
            return ((color)p[3] << COLOR_BITSHIFT_ALPHA) | ((color)p[0] << COLOR_BITSHIFT_RED)
                   | ((color)p[1] << COLOR_BITSHIFT_GREEN) | ((color)p[2] << COLOR_BITSHIFT_BLUE);
        }

        SDL_Texture* texture_of(ImTextureID id) {
            return (SDL_Texture*)(intptr_t)id;
        }

        void destroy_imgui_texture(ImTextureData* tex) {
            if (tex->TexID != ImTextureID_Invalid) {
                g_render.destroy_texture(texture_of(tex->TexID));
            }
            tex->SetTexID(ImTextureID_Invalid);
            tex->SetStatus(ImTextureStatus_Destroyed);
        }

        void upload_imgui_texture(ImTextureData* tex) {
            if (tex->TexID != ImTextureID_Invalid) {
                g_render.destroy_texture(texture_of(tex->TexID));
            }
            std::vector<color> pixels((size_t)tex->Width * tex->Height);
            const unsigned char* src = (const unsigned char*)tex->GetPixels();
            for (size_t i = 0; i < pixels.size(); ++i) {
                if (tex->Format == ImTextureFormat_Alpha8) {
                    const unsigned char p[4] = {255, 255, 255, src[i]};
                    pixels[i] = rgba_to_color(p);
                } else {
                    pixels[i] = rgba_to_color(src + i * 4);
                }
            }
            SDL_Texture* texture = g_render.create_texture_from_buffer(pixels.data(), tex->Width, tex->Height);
            tex->SetTexID((ImTextureID)(intptr_t)texture);
            tex->SetStatus(ImTextureStatus_OK);
        }

        void update_imgui_texture(ImTextureData* tex) {
            switch (tex->Status) {
            case ImTextureStatus_WantCreate:
            case ImTextureStatus_WantUpdates:
                upload_imgui_texture(tex);
                break;
            case ImTextureStatus_WantDestroy:
                if (tex->UnusedFrames > 0) {
                    destroy_imgui_texture(tex);
                }
                break;
            default:
                break;
            }
        }

        rect draw_clip(const ImVec4& clip, vec2i display, bool& empty) {
            const int x0 = std::max(0, (int)clip.x);
            const int y0 = std::max(0, (int)clip.y);
            const int x1 = std::min(display.x, (int)clip.z);
            const int y1 = std::min(display.y, (int)clip.w);
            empty = x1 <= x0 || y1 <= y0;
            if (x0 == 0 && y0 == 0 && x1 == display.x && y1 == display.y) {
                return rect{{0, 0}, {0, 0}};
            }
            return rect{{x0, y0}, {x1, y1}};
        }

        void run_call(const ImDrawList*, const ImDrawCmd* cmd);
        void log_compare_summary();

        struct queued_sprite_t {
            int vertex;
            size_t material;
            sprite_draw_t sprite;
            rect clip;
        };

        void set_device_clip(rect r) {
            if (r.valid()) {
                g_render.set_clip_rectangle(r.mn, r.w(), r.h());
            } else {
                g_render.reset_clip_rectangle();
            }
        }

        struct ui_imgui_t final : render_sink_t {
            e_ui_backend backend = UI_BACKEND_LEGACY;
            ImGuiContext* context = nullptr;
            ImDrawList* draw_list = nullptr;
            ImDrawList* pass_list = nullptr;
            std::vector<render_material_t> materials;
            std::vector<queued_sprite_t> sprites;
            std::vector<std::function<void()>> calls;
            ImTextureID texture = ImTextureID_Invalid;
            ImVec4 clip = {};
            bool clip_pushed = false;
            bool texture_pushed = false;
            bool active = false;
            bool frame_open = false;

            void create_context() {
                ImGuiContext* previous = ImGui::GetCurrentContext();
                context = ImGui::CreateContext();
                ImGui::SetCurrentContext(context);
                ImGuiIO& io = ImGui::GetIO();
                io.IniFilename = nullptr;
                io.LogFilename = nullptr;
                io.BackendRendererName = "akhenaten_ui";
                io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures | ImGuiBackendFlags_RendererHasVtxOffset;
                io.ConfigFlags |= ImGuiConfigFlags_NoMouseCursorChange | ImGuiConfigFlags_NoMouse;
                io.MousePos = ImVec2(-FLT_MAX, -FLT_MAX);
                io.ConfigDebugHighlightIdConflicts = false;
                ImGui::SetCurrentContext(previous);
            }

            size_t material_id(const render_material_t& m) {
                for (size_t i = materials.size(); i-- > 0;) {
                    const render_material_t& known = materials[i];
                    if (known.texture == m.texture && known.blend == m.blend && known.linear == m.linear) {
                        return i;
                    }
                }
                materials.push_back(m);
                return materials.size() - 1;
            }

            void set_clip(rect r) {
                const ImVec4 wanted = r.valid() ? ImVec4((float)r.mn.x, (float)r.mn.y, (float)r.mx.x, (float)r.mx.y)
                                                : ImVec4(0.0f, 0.0f, (float)screen_width(), (float)screen_height());
                if (clip_pushed && std::memcmp(&wanted, &clip, sizeof(ImVec4)) == 0) {
                    return;
                }
                if (clip_pushed) {
                    draw_list->PopClipRect();
                }
                draw_list->PushClipRect(ImVec2(wanted.x, wanted.y), ImVec2(wanted.z, wanted.w), false);
                clip = wanted;
                clip_pushed = true;
            }

            void set_texture(ImTextureID id) {
                if (texture_pushed && texture == id) {
                    return;
                }
                if (texture_pushed) {
                    draw_list->PopTexture();
                }
                draw_list->PushTexture(ImTextureRef(id));
                texture = id;
                texture_pushed = true;
            }

            void sprite(const render_material_t& m, const sprite_draw_t& s, vec2i texture_size, rect r) override {
                set_clip(r);
                const size_t material = material_id(m);
                set_texture(material_texture_id(material));
                sprites.push_back({draw_list->VtxBuffer.Size, material, s, r});
                const float inv_w = 1.0f / (float)texture_size.x;
                const float inv_h = 1.0f / (float)texture_size.y;
                float u0 = (float)s.src_x * inv_w;
                float u1 = (float)(s.src_x + s.src_w) * inv_w;
                const float v0 = (float)s.src_y * inv_h;
                const float v1 = (float)(s.src_y + s.src_h) * inv_h;
                if (s.mirrored) {
                    std::swap(u0, u1);
                }
                const float x0 = s.dst_x;
                const float y0 = s.dst_y;
                const float x1 = s.dst_x + s.dst_w;
                const float y1 = s.dst_y + s.dst_h;
                draw_list->PrimReserve(6, 4);
                draw_list->PrimQuadUV(ImVec2(x0, y0), ImVec2(x1, y0), ImVec2(x1, y1), ImVec2(x0, y1), ImVec2(u0, v0),
                  ImVec2(u1, v0), ImVec2(u1, v1), ImVec2(u0, v1), IM_COL32(s.r, s.g, s.b, s.a));
            }

            void deferred(std::function<void()> call) override {
                calls.push_back(std::move(call));
                draw_list->AddCallback(&run_call, (void*)(intptr_t)(calls.size() - 1));
            }

            const queued_sprite_t* find_sprite(int vertex) const {
                auto it = std::lower_bound(sprites.begin(), sprites.end(), vertex,
                  [](const queued_sprite_t& q, int v) { return q.vertex < v; });
                return it != sprites.end() && it->vertex == vertex ? &*it : nullptr;
            }

            bool replay_sprites(const ImDrawCmd& cmd, const ImDrawIdx* indices) {
                if (cmd.ElemCount % 6 != 0) {
                    return false;
                }
                const unsigned quads = cmd.ElemCount / 6;
                for (unsigned k = 0; k < quads; ++k) {
                    if (!find_sprite((int)(cmd.VtxOffset + indices[cmd.IdxOffset + k * 6]))) {
                        return false;
                    }
                }
                for (unsigned k = 0; k < quads; ++k) {
                    const queued_sprite_t* q = find_sprite((int)(cmd.VtxOffset + indices[cmd.IdxOffset + k * 6]));
                    if (k == 0) {
                        set_device_clip(q->clip);
                    }
                    const render_material_t& m = materials[q->material];
                    sprite_draw_t s = q->sprite;
                    s.material = g_render.material(m.texture, m.blend, m.linear);
                    g_render.draw_sprite(s);
                }
                return true;
            }

            render_material_t material_of(ImTextureID id) const {
                if (is_material_texture_id(id)) {
                    return materials[material_index(id)];
                }
                return render_material_t{texture_of(id), (int)g_render.straight_alpha(), false};
            }

            void update_textures(ImDrawData* data) {
                if (data->Textures) {
                    for (ImTextureData* tex : *data->Textures) {
                        update_imgui_texture(tex);
                    }
                }
            }

            void render_list(const ImDrawList* list, vec2i display) {
                const ImDrawVert* vertices = list->VtxBuffer.Data;
                const ImDrawIdx* indices = list->IdxBuffer.Data;
                for (const ImDrawCmd& cmd : list->CmdBuffer) {
                    if (cmd.UserCallback) {
                        if (cmd.UserCallback != ImDrawCallback_ResetRenderState) {
                            cmd.UserCallback(list, &cmd);
                        }
                        continue;
                    }
                    if (cmd.ElemCount == 0) {
                        continue;
                    }
                    if (is_material_texture_id(cmd.GetTexID()) && list == draw_list && replay_sprites(cmd, indices)) {
                        continue;
                    }
                    bool empty = false;
                    const rect r = draw_clip(cmd.ClipRect, display, empty);
                    if (empty) {
                        continue;
                    }
                    const ImDrawVert* v = vertices + cmd.VtxOffset;
                    const render_geometry_t geometry{&v->pos.x, (int)sizeof(ImDrawVert), (const SDL_Color*)&v->col,
                      (int)sizeof(ImDrawVert), &v->uv.x, (int)sizeof(ImDrawVert),
                      list->VtxBuffer.Size - (int)cmd.VtxOffset, indices + cmd.IdxOffset, (int)cmd.ElemCount,
                      (int)sizeof(ImDrawIdx)};
                    g_render.draw_geometry(material_of(cmd.GetTexID()), geometry, r);
                }
            }

            void render_lists(const ImDrawList* const* lists, int count, vec2i display) {
                const rect device_clip = g_render.clip_rectangle();
                for (int i = 0; i < count; ++i) {
                    render_list(lists[i], display);
                }
                set_device_clip(device_clip);
            }

            struct context_scope {
                ImGuiContext* previous;
                explicit context_scope(ImGuiContext* ctx) : previous(ImGui::GetCurrentContext()) {
                    ImGui::SetCurrentContext(ctx);
                }
                ~context_scope() { ImGui::SetCurrentContext(previous); }
            };

            void feed_input() {
                ImGuiIO& io = ImGui::GetIO();
                const mouse& m = mouse::get();
                if (m.is_inside_window) {
                    io.AddMousePosEvent((float)m.x, (float)m.y);
                } else {
                    io.AddMousePosEvent(-FLT_MAX, -FLT_MAX);
                }
                const mouse_button* buttons[] = {&m.left, &m.right, &m.middle};
                for (int i = 0; i < 3; ++i) {
                    if (buttons[i]->went_down) {
                        io.AddMouseButtonEvent(i, true);
                    }
                    if (buttons[i]->went_up) {
                        io.AddMouseButtonEvent(i, false);
                    }
                }
            }

            void begin_frame() {
                if (frame_open) {
                    end_frame();
                }
                if (!context) {
                    create_context();
                }
                context_scope scope(context);
                ImGuiIO& io = ImGui::GetIO();
                io.DisplaySize = ImVec2((float)screen_width(), (float)screen_height());
                io.DeltaTime = 1.0f / 60.0f;
                feed_input();
                ImGui::NewFrame();
                ImGui::SetNextWindowPos(ImVec2(0.0f, 0.0f));
                ImGui::SetNextWindowSize(io.DisplaySize);
                ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0.0f, 0.0f));
                ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
                ImGui::Begin("##ui", nullptr,
                  ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoBackground | ImGuiWindowFlags_NoSavedSettings
                    | ImGuiWindowFlags_NoInputs | ImGuiWindowFlags_NoFocusOnAppearing
                    | ImGuiWindowFlags_NoBringToFrontOnFocus | ImGuiWindowFlags_NoNav);
                ImGui::PopStyleVar(2);
                frame_open = true;
            }

            void end_frame() {
                if (!frame_open) {
                    return;
                }
                end_pass();
                context_scope scope(context);
                ImGui::End();
                ImGui::Render();
                ImDrawData* data = ImGui::GetDrawData();
                update_textures(data);
                render_lists(data->CmdLists.Data, data->CmdLists.Size,
                  {(int)data->DisplaySize.x, (int)data->DisplaySize.y});
                frame_open = false;
            }

            void begin_pass() {
                if (backend != UI_BACKEND_IMGUI || active) {
                    return;
                }
                if (!frame_open) {
                    begin_frame();
                }
                context_scope scope(context);
                if (!pass_list) {
                    pass_list = IM_NEW(ImDrawList)(ImGui::GetDrawListSharedData());
                }
                pass_list->_ResetForNewFrame();
                pass_list->PushClipRectFullScreen();
                draw_list = pass_list;
                active = true;
                g_render.set_sink(this);
            }

            void end_pass() {
                if (!active) {
                    return;
                }
                g_render.set_sink(nullptr);
                if (clip_pushed) {
                    draw_list->PopClipRect();
                    clip_pushed = false;
                }
                if (texture_pushed) {
                    draw_list->PopTexture();
                    texture_pushed = false;
                }
                render_lists(&pass_list, 1, {screen_width(), screen_height()});
                draw_list = nullptr;
                materials.clear();
                sprites.clear();
                calls.clear();
                active = false;
            }

            uint32_t item_add(int kind, vec2i pos, vec2i size) {
                if (!frame_open) {
                    return 0;
                }
                context_scope scope(context);
                const int key[5] = {kind, pos.x, pos.y, size.x, size.y};
                ImGuiWindow* window = ImGui::GetCurrentWindow();
                const ImGuiID id = ImHashData(key, sizeof(key), window->IDStack.back());
                const ImRect bb((float)pos.x, (float)pos.y, (float)(pos.x + size.x), (float)(pos.y + size.y));
                ImGui::ItemAdd(bb, id, nullptr, ImGuiItemFlags_NoNav);
                return id;
            }

            void item_hovered(uint32_t id) {
                if (!frame_open) {
                    return;
                }
                context_scope scope(context);
                ImGui::SetHoveredID(id);
            }

            void shutdown() {
                if (!context) {
                    return;
                }
                end_frame();
                IM_DELETE(pass_list);
                pass_list = nullptr;
                ImGuiContext* previous = ImGui::GetCurrentContext();
                if (previous == context) {
                    previous = nullptr;
                }
                ImGui::SetCurrentContext(context);
                for (ImTextureData* tex : ImGui::GetPlatformIO().Textures) {
                    if (tex->RefCount == 1) {
                        destroy_imgui_texture(tex);
                    }
                }
                ImGui::DestroyContext(context);
                context = nullptr;
                ImGui::SetCurrentContext(previous);
            }
        };

        ui_imgui_t g_ui_imgui;

        void run_call(const ImDrawList*, const ImDrawCmd* cmd) {
            g_ui_imgui.calls[(size_t)(intptr_t)cmd->UserCallbackData]();
        }

    } // namespace

    void set_backend(e_ui_backend backend) {
        g_ui_imgui.backend = backend;
    }

    e_ui_backend backend() {
        return g_ui_imgui.backend;
    }

    bool parse_backend(pcstr name, e_ui_backend& out) {
        if (!name || !*name || !strcmp(name, "legacy")) {
            out = UI_BACKEND_LEGACY;
            return true;
        }
        if (!strcmp(name, "imgui")) {
            out = UI_BACKEND_IMGUI;
            return true;
        }
        if (!strcmp(name, "compare")) {
            out = UI_BACKEND_COMPARE;
            return true;
        }
        return false;
    }

    void imgui_begin_pass() {
        g_ui_imgui.begin_pass();
    }

    void imgui_end_pass() {
        g_ui_imgui.end_pass();
    }

    void imgui_frame_begin() {
        g_ui_imgui.begin_frame();
    }

    void imgui_frame_end() {
        g_ui_imgui.end_frame();
    }

    uint32_t imgui_item_add(int kind, vec2i pos, vec2i size) {
        return g_ui_imgui.item_add(kind, pos, size);
    }

    void imgui_item_hovered(uint32_t id) {
        g_ui_imgui.item_hovered(id);
    }

    void imgui_shutdown() {
        log_compare_summary();
        g_ui_imgui.shutdown();
    }

} // namespace ui

namespace ui {

    namespace {

        struct backend_compare_t {
            std::vector<color> base;
            std::vector<color> legacy;
            std::vector<color> imgui;
            std::vector<color> again;
            int flushes = 0;
            int warmups = 0;
            int mismatches = 0;
            int64_t drawn = 0;

            void run_with(e_ui_backend b, const std::function<void()>& run) {
                g_ui_imgui.backend = b;
                run();
                g_ui_imgui.backend = UI_BACKEND_COMPARE;
            }

            void report(vec2i size) {
                int count = 0;
                vec2i mn{size.x, size.y};
                vec2i mx{-1, -1};
                size_t first = 0;
                for (int y = 0; y < size.y; ++y) {
                    for (int x = 0; x < size.x; ++x) {
                        const size_t i = (size_t)y * size.x + x;
                        drawn += legacy[i] != base[i];
                        if (legacy[i] == imgui[i]) {
                            continue;
                        }
                        if (!count) {
                            first = i;
                        }
                        ++count;
                        mn = {std::min(mn.x, x), std::min(mn.y, y)};
                        mx = {std::max(mx.x, x), std::max(mx.y, y)};
                    }
                }
                ++flushes;
                if (!count) {
                    return;
                }
                ++mismatches;
                logs::warn("[ui-compare] window=%s pixels=%d box=%d,%d..%d,%d first=%d,%d legacy=%08X imgui=%08X",
                  window_get_id().c_str(), count, mn.x, mn.y, mx.x, mx.y, (int)(first % size.x), (int)(first / size.x),
                  legacy[first], imgui[first]);
            }

            void compare(const std::function<void()>& run) {
                const vec2i size{screen_width(), screen_height()};
                const size_t n = (size_t)size.x * size.y;
                base.resize(n);
                legacy.resize(n);
                imgui.resize(n);
                if (!g_render.save_screen_buffer(base.data(), 0, 0, size.x, size.y, size.x)) {
                    run_with(UI_BACKEND_IMGUI, run);
                    return;
                }
                run_with(UI_BACKEND_LEGACY, run);
                g_render.save_screen_buffer(legacy.data(), 0, 0, size.x, size.y, size.x);
                g_render.restore_screen_buffer(base.data(), 0, 0, size.x, size.y);
                run_with(UI_BACKEND_IMGUI, run);
                g_render.save_screen_buffer(imgui.data(), 0, 0, size.x, size.y, size.x);
                if (legacy != imgui) {
                    again.resize(n);
                    g_render.restore_screen_buffer(base.data(), 0, 0, size.x, size.y);
                    run_with(UI_BACKEND_LEGACY, run);
                    g_render.save_screen_buffer(again.data(), 0, 0, size.x, size.y, size.x);
                    if (again == imgui) {
                        ++warmups;
                        legacy.swap(again);
                    }
                }
                report(size);
            }
        };

        backend_compare_t g_backend_compare;

        void log_compare_summary() {
            if (g_backend_compare.flushes) {
                logs::info("[ui-compare] flushes=%d mismatched=%d warmups=%d drawn_pixels=%lld",
                  g_backend_compare.flushes, g_backend_compare.mismatches, g_backend_compare.warmups,
                  (long long)g_backend_compare.drawn);
            }
        }

    } // namespace

    void compare_backends(const std::function<void()>& run) {
        g_backend_compare.compare(run);
    }

} // namespace ui
