#include "graphics/elements/ui_imgui.h"

#include "graphics/color.h"
#include "graphics/render_device.h"
#include "graphics/render_stats.h"
#include "core/system_time.h"
#include "graphics/screen.h"
#include "input/keyboard.h"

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

        struct queued_sprite_t {
            int vertex;
            size_t material;
            sprite_draw_t sprite;
            rect clip;
        };

        bool same_clip(rect a, rect b) {
            if (!a.valid() || !b.valid()) {
                return a.valid() == b.valid();
            }
            return a.mn == b.mn && a.mx == b.mx;
        }

        void set_device_clip(rect r) {
            if (r.valid()) {
                g_render.set_clip_rectangle(r.mn, r.w(), r.h());
            } else {
                g_render.reset_clip_rectangle();
            }
        }

        struct ui_imgui_t final : render_sink_t {
            ImGuiContext* context = nullptr;
            ImDrawList* draw_list = nullptr;
            ImDrawList* pass_list = nullptr;
            std::vector<render_material_t> materials;
            std::vector<queued_sprite_t> sprites;
            std::vector<std::function<void()>> calls;
            ImTextureID texture = ImTextureID_Invalid;
            ImVec4 clip = {};
            rect ui_clip = {{0, 0}, {0, 0}};
            rect outer_clip = {{0, 0}, {0, 0}};
            bool clip_pushed = false;
            bool texture_pushed = false;
            bool active = false;
            bool frame_open = false;
            time_millis last_frame_ms = 0;
            bool wheel_taken = false;
            int text_edit_frame = -1;
            int text_focus_frame = -1;
            ImGuiID prev_active_id = 0;
            int prev_active_button = -1;
            ImGuiID world_id = 0;

            struct id_scope {
                ImGuiID seed;
                int next_item;
            };
            ImVector<id_scope> id_scopes;

            ImGuiIO* io_for_event() {
                if (!context) {
                    create_context();
                }
                return &context->IO;
            }

            void create_context() {
                ImGuiContext* previous = ImGui::GetCurrentContext();
                context = ImGui::CreateContext();
                ImGui::SetCurrentContext(context);
                ImGuiIO& io = ImGui::GetIO();
                io.IniFilename = nullptr;
                io.LogFilename = nullptr;
                io.BackendRendererName = "akhenaten_ui";
                io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures | ImGuiBackendFlags_RendererHasVtxOffset;
                io.ConfigFlags |= ImGuiConfigFlags_NoMouseCursorChange;
                io.MousePos = ImVec2(-FLT_MAX, -FLT_MAX);
#ifdef NDEBUG
                io.ConfigDebugHighlightIdConflicts = false;
#else
                io.ConfigDebugHighlightIdConflicts = true;
#endif
                io.MouseDoubleClickTime = 0.5f;
                io.MouseDoubleClickMaxDist = 32.0f;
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
                const time_millis now = time_get_millis();
                io.DeltaTime = last_frame_ms && now > last_frame_ms ? (now - last_frame_ms) / 1000.0f : 0.001f;
                last_frame_ms = now;
                prev_active_id = context->ActiveId;
                prev_active_button = context->ActiveIdMouseButton;
                ImGui::NewFrame();
                wheel_taken = false;
                id_scopes.clear();
                begin_screen_window("##ui", false);
                frame_open = true;
            }

            static ImGuiWindowFlags layer_flags(bool inputs) {
                ImGuiWindowFlags flags = ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoBackground
                                         | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoFocusOnAppearing
                                         | ImGuiWindowFlags_NoBringToFrontOnFocus | ImGuiWindowFlags_NoNav
                                         | ImGuiWindowFlags_NoScrollWithMouse | ImGuiWindowFlags_NoMove;
                if (!inputs) {
                    flags |= ImGuiWindowFlags_NoInputs;
                }
                return flags;
            }

            static void begin_layer(const char* name, bool inputs) {
                ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0.0f, 0.0f));
                ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
                ImGui::PushStyleVar(ImGuiStyleVar_WindowMinSize, ImVec2(1.0f, 1.0f));
                ImGui::Begin(name, nullptr, layer_flags(inputs));
                ImGui::PopStyleVar(3);
            }

            static void begin_screen_window(const char* name, bool inputs) {
                ImGui::SetNextWindowPos(ImVec2(0.0f, 0.0f));
                ImGui::SetNextWindowSize(ImGui::GetIO().DisplaySize);
                begin_layer(name, inputs);
            }

            uint32_t window_begin(const char* name, bool inputs) {
                if (!frame_open) {
                    return 0;
                }
                context_scope scope(context);
                begin_screen_window(name, inputs);
                return ImGui::GetCurrentWindow()->ID;
            }

            uint32_t passive_window_begin() {
                if (!frame_open) {
                    return 0;
                }
                context_scope scope(context);
                char name[256];
                ImFormatString(name, sizeof(name), "%s/passive", ImGui::GetCurrentWindow()->Name);
                begin_screen_window(name, false);
                return ImGui::GetCurrentWindow()->ID;
            }

            uint32_t hud_window_begin(const char* hud_name, bool inputs, vec2i pos, vec2i size) {
                if (!frame_open) {
                    return 0;
                }
                context_scope scope(context);
                char name[256];
                ImFormatString(name, sizeof(name), "%s/%s", ImGui::GetCurrentWindow()->Name, hud_name);
                ImGui::SetNextWindowPos(ImVec2((float)pos.x, (float)pos.y));
                ImGui::SetNextWindowSize(ImVec2((float)ImMax(size.x, 1), (float)ImMax(size.y, 1)));
                begin_layer(name, inputs);
                ImGuiWindow* window = ImGui::GetCurrentWindow();
                ImGui::BringWindowToDisplayFront(window);
                return window->ID;
            }

            bool world_item(const char* name) {
                if (!frame_open) {
                    return false;
                }
                context_scope scope(context);
                ImGuiWindow* window = ImGui::GetCurrentWindow();
                const ImGuiID id = window->GetID(name);
                world_id = id;
                const ImRect bb(window->Pos.x, window->Pos.y, window->Pos.x + window->Size.x,
                  window->Pos.y + window->Size.y);
                ImGui::SetNextItemAllowOverlap();
                ImGui::ItemAdd(bb, id, nullptr, ImGuiItemFlags_NoNav);
                bool hovered = false;
                bool held = false;
                ImGui::ButtonBehavior(bb, id, &hovered, &held,
                  ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonRight
                    | ImGuiButtonFlags_MouseButtonMiddle);
                return hovered || ImGui::GetActiveID() == id || context->ActiveIdPreviousFrame == id;
            }

            void window_end(uint32_t id) {
                if (!frame_open || !id) {
                    return;
                }
                context_scope scope(context);
                if (ImGui::GetCurrentWindow()->ID == id) {
                    ImGui::End();
                }
            }

            uint32_t current_window() {
                if (!frame_open) {
                    return 0;
                }
                context_scope scope(context);
                return ImGui::GetCurrentWindow()->ID;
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
                if (active) {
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
                ui_clip = rect{{0, 0}, {0, 0}};
                active = true;
            }

            void close_pass(bool render) {
                if (!active) {
                    return;
                }
                if (clip_pushed) {
                    draw_list->PopClipRect();
                    clip_pushed = false;
                }
                if (texture_pushed) {
                    draw_list->PopTexture();
                    texture_pushed = false;
                }
                if (render) {
                    render_lists(&pass_list, 1, {screen_width(), screen_height()});
                }
                draw_list = nullptr;
                materials.clear();
                sprites.clear();
                calls.clear();
                active = false;
            }

            void end_pass() { close_pass(true); }

            void switch_device_clip(rect from, rect to) {
                if (!same_clip(from, to)) {
                    set_device_clip(to);
                }
            }

            bool record_begin() {
                if (!frame_open) {
                    return false;
                }
                begin_pass();
                outer_clip = g_render.clip_rectangle();
                switch_device_clip(outer_clip, ui_clip);
                g_render.set_sink(this);
                return true;
            }

            void record_end() {
                g_render.set_sink(nullptr);
                ui_clip = g_render.clip_rectangle();
                switch_device_clip(ui_clip, outer_clip);
            }

            size_t mark() {
                if (!frame_open) {
                    return 0;
                }
                begin_pass();
                draw_list->AddCallback(ImDrawCallback_ResetRenderState, nullptr);
                return (size_t)draw_list->CmdBuffer.Size - 2;
            }

            void move_below(size_t from, size_t below) {
                if (!active || below >= from || from >= (size_t)draw_list->CmdBuffer.Size) {
                    return;
                }
                ImDrawCmd* cmds = draw_list->CmdBuffer.Data;
                std::rotate(cmds + below, cmds + from, cmds + draw_list->CmdBuffer.Size);
                draw_list->AddDrawCmd();
            }

            void push_id_scope(const char* key) {
                if (!frame_open) {
                    return;
                }
                context_scope scope(context);
                const ImGuiID parent
                  = id_scopes.empty() ? ImGui::GetCurrentWindow()->IDStack.back() : id_scopes.back().seed;
                id_scopes.push_back({ImHashStr(key, 0, parent), 0});
            }

            void pop_id_scope() {
                if (!id_scopes.empty()) {
                    id_scopes.pop_back();
                }
            }

            ImGuiID item_id(int kind, vec2i pos, vec2i size) {
                if (!id_scopes.empty()) {
                    id_scope& scope = id_scopes.back();
                    const int key[2] = {kind, scope.next_item++};
                    return ImHashData(key, sizeof(key), scope.seed);
                }
                const int key[5] = {kind, pos.x, pos.y, size.x, size.y};
                return ImHashData(key, sizeof(key), ImGui::GetCurrentWindow()->IDStack.back());
            }

            uint32_t item_add(int kind, vec2i pos, vec2i size) {
                if (!frame_open) {
                    return 0;
                }
                context_scope scope(context);
                const ImGuiID id = item_id(kind, pos, size);
                const ImRect bb((float)pos.x, (float)pos.y, (float)(pos.x + size.x), (float)(pos.y + size.y));
                ImGui::ItemAdd(bb, id, nullptr, ImGuiItemFlags_NoNav);
                return id;
            }

            imgui_button_state button(int kind, vec2i pos, vec2i size, ::rect clip, imgui_press press) {
                imgui_button_state state;
                if (!frame_open) {
                    return state;
                }
                context_scope scope(context);
                state.id = item_id(kind, pos, size);
                ImRect bb((float)pos.x, (float)pos.y, (float)(pos.x + size.x), (float)(pos.y + size.y));
                if (clip.valid()) {
                    bb.ClipWithFull(ImRect((float)clip.mn.x, (float)clip.mn.y, (float)clip.mx.x, (float)clip.mx.y));
                }
                ImGui::SetNextItemAllowOverlap();
                if (!ImGui::ItemAdd(bb, state.id, nullptr, ImGuiItemFlags_NoNav) || bb.GetWidth() <= 0.0f
                    || bb.GetHeight() <= 0.0f) {
                    return state;
                }
                ImGuiButtonFlags flags = ImGuiButtonFlags_MouseButtonLeft;
                if (press == imgui_press::left_right_on_release) {
                    flags |= ImGuiButtonFlags_MouseButtonRight;
                } else if (press == imgui_press::left_on_click) {
                    flags |= ImGuiButtonFlags_PressedOnClick;
                }
                const ImGuiContext& g = *ImGui::GetCurrentContext();
                const bool was_active = g.ActiveId == state.id;
                const bool pressed = ImGui::ButtonBehavior(bb, state.id, &state.hovered, &state.held, flags);
                const int active_button = was_active ? g.ActiveIdMouseButton : -1;
                if (state.held) {
                    const ImGuiIO& io = ImGui::GetIO();
                    state.down_ms = io.MouseDownDuration[ImGuiMouseButton_Left] * 1000.0f;
                    state.down_prev_ms = io.MouseDownDurationPrev[ImGuiMouseButton_Left] * 1000.0f;
                }
                if (pressed) {
                    state.right_pressed = active_button == ImGuiMouseButton_Right;
                    state.left_pressed = !state.right_pressed;
                }
                return state;
            }

            imgui_button_state text_field(int kind, vec2i pos, vec2i size, ::rect clip, const uint8_t* text) {
                const imgui_button_state state = button(kind, pos, size, clip, imgui_press::left_on_release);
                keyboard_t& kb = keyboard();
                if (!frame_open || !kb.is_editing() || !kb.is_capturing_buffer(text)) {
                    return state;
                }
                text_focus_frame = context->FrameCount;
                if (text_edit_frame == context->FrameCount) {
                    return state;
                }
                text_edit_frame = context->FrameCount;
                context_scope scope(context);
                edit_text(kb);
                return state;
            }

            static void edit_text(keyboard_t& kb) {
                const ImGuiIO& io = ImGui::GetIO();
                for (const ImWchar c : io.InputQueueCharacters) {
                    char utf8[5];
                    ImTextCharToUtf8(utf8, c);
                    kb.type_text(utf8);
                }
                struct edit_key {
                    ImGuiKey key;
                    void (keyboard_t::*press)();
                    bool repeat;
                };
                static const edit_key keys[] = {
                  {ImGuiKey_Backspace, &keyboard_t::press_backspace, true},
                  {ImGuiKey_Delete, &keyboard_t::press_delete, true},
                  {ImGuiKey_Insert, &keyboard_t::press_insert, false},
                  {ImGuiKey_LeftArrow, &keyboard_t::press_left, true},
                  {ImGuiKey_RightArrow, &keyboard_t::press_right, true},
                  {ImGuiKey_Home, &keyboard_t::press_home, true},
                  {ImGuiKey_End, &keyboard_t::press_end, true},
                };
                for (const edit_key& k : keys) {
                    if (ImGui::IsKeyPressed(k.key, k.repeat)) {
                        (kb.*k.press)();
                    }
                }
                const bool plain = !io.KeyCtrl && !io.KeyAlt && !io.KeySuper;
                if (plain && (ImGui::IsKeyPressed(ImGuiKey_Enter) || ImGui::IsKeyPressed(ImGuiKey_KeypadEnter))) {
                    kb.press_return();
                }
            }

            bool text_field_focused() const { return context && text_focus_frame >= context->FrameCount - 1; }

            int input_char(int index) const {
                if (!context || index < 0 || index >= context->IO.InputQueueCharacters.Size) {
                    return 0;
                }
                return context->IO.InputQueueCharacters[index];
            }

            int list_scroll_keys(int page_lines) {
                if (!frame_open) {
                    return 0;
                }
                context_scope scope(context);
                const ImGuiIO& io = ImGui::GetIO();
                if (io.KeyCtrl || io.KeyAlt || io.KeySuper) {
                    return 0;
                }
                auto presses = [&io](ImGuiKey key) {
                    return ImGui::GetKeyPressedAmount(key, io.KeyRepeatDelay, io.KeyRepeatRate);
                };
                const int lines = presses(ImGuiKey_DownArrow) - presses(ImGuiKey_UpArrow);
                const int pages = presses(ImGuiKey_PageDown) - presses(ImGuiKey_PageUp);
                return lines + pages * page_lines;
            }

            float take_wheel(::rect area) {
                if (!frame_open || wheel_taken) {
                    return 0.0f;
                }
                context_scope scope(context);
                const ImGuiIO& io = ImGui::GetIO();
                if (io.MouseWheel == 0.0f || !ImGui::IsWindowHovered()) {
                    return 0.0f;
                }
                if (area.valid() && !area.inside({(int)io.MousePos.x, (int)io.MousePos.y})) {
                    return 0.0f;
                }
                wheel_taken = true;
                return io.MouseWheel;
            }

            vec2i mouse_pos() {
                if (!mouse_valid()) {
                    return {-1, -1};
                }
                const ImVec2 p = context->IO.MousePos;
                return {(int)p.x, (int)p.y};
            }

            bool key_pressed(int key, bool repeat) {
                if (!context) {
                    return false;
                }
                context_scope scope(context);
                return ImGui::IsKeyPressed((ImGuiKey)key, repeat);
            }

            bool key_released(int key) {
                if (!context) {
                    return false;
                }
                context_scope scope(context);
                return ImGui::IsKeyReleased((ImGuiKey)key);
            }

            int key_mods() { return context ? (int)context->IO.KeyMods : 0; }

            bool ui_has_mouse() {
                if (!context) {
                    return false;
                }
                const ImGuiContext& g = *context;
                const bool on_item = (g.HoveredId && g.HoveredId != world_id) || (g.ActiveId && g.ActiveId != world_id);
                if (!on_item) {
                    return false;
                }
                for (int button = ImGuiMouseButton_Left; button <= ImGuiMouseButton_Right; ++button) {
                    if (g.IO.MouseClicked[button] || g.IO.MouseReleased[button]) {
                        return true;
                    }
                }
                return false;
            }

            bool hovering_rect(vec2i pos, vec2i size) {
                if (!frame_open) {
                    return false;
                }
                context_scope scope(context);
                const ImVec2 mouse_pos = ImGui::GetIO().MousePos;
                return ImGui::IsWindowHovered()
                       && ImGui::IsMouseHoveringRect(ImVec2((float)pos.x, (float)pos.y),
                         ImVec2((float)(pos.x + size.x), (float)(pos.y + size.y)), false)
                       && g_render.inside_clip_rectangle({(int)mouse_pos.x, (int)mouse_pos.y});
            }

            imgui_mouse_button_state mouse_button_state(int button) const {
                imgui_mouse_button_state state;
                if (!context || button < 0 || button >= ImGuiMouseButton_COUNT) {
                    return state;
                }
                const ImGuiIO& io = context->IO;
                state.down = io.MouseDown[button];
                state.pressed = io.MouseClicked[button];
                state.released = io.MouseReleased[button];
                state.drag_distance_sqr = io.MouseDragMaxDistanceSqr[button];
                state.double_clicked = io.MouseReleased[button] && io.MouseClickedLastCount[button] >= 2;
                state.taken_by_ui = io.MouseReleased[button] && prev_active_id && prev_active_id != world_id
                                    && prev_active_button == button;
                return state;
            }

            vec2i mouse_delta() const {
                if (!context) {
                    return {0, 0};
                }
                const ImVec2 d = context->IO.MouseDelta;
                return {(int)d.x, (int)d.y};
            }

            float mouse_wheel() const { return context ? context->IO.MouseWheel : 0.0f; }

            bool mouse_valid() const {
                return context && context->IO.MousePos.x > -FLT_MAX && context->IO.MousePos.y > -FLT_MAX;
            }

            bool mouse_down() {
                if (!context) {
                    return false;
                }
                return context->IO.MouseDown[ImGuiMouseButton_Left];
            }

            bool mouse_released() {
                if (!context) {
                    return false;
                }
                context_scope scope(context);
                return ImGui::IsMouseReleased(ImGuiMouseButton_Left);
            }

            bool double_clicked() {
                if (!context) {
                    return false;
                }
                context_scope scope(context);
                return ImGui::IsMouseReleased(ImGuiMouseButton_Left)
                       && context->IO.MouseClickedLastCount[ImGuiMouseButton_Left] >= 2;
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

    bool imgui_record_begin() {
        return g_ui_imgui.record_begin();
    }

    void imgui_record_end() {
        g_ui_imgui.record_end();
    }

    void imgui_end_pass() {
        render_stats::recorded_scope recorded;
        render_stats::phase_scope phase(render_stats::phase_ui);
        g_ui_imgui.end_pass();
    }

    void imgui_discard_pass() {
        g_ui_imgui.close_pass(false);
    }

    size_t imgui_command_mark() {
        return g_ui_imgui.mark();
    }

    void imgui_move_commands_below(size_t from, size_t below) {
        g_ui_imgui.move_below(from, below);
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

    void imgui_push_id_scope(const char* key) {
        g_ui_imgui.push_id_scope(key);
    }

    void imgui_pop_id_scope() {
        g_ui_imgui.pop_id_scope();
    }

    imgui_button_state imgui_text_field(int kind, vec2i pos, vec2i size, ::rect clip, const uint8_t* text) {
        return g_ui_imgui.text_field(kind, pos, size, clip, text);
    }

    bool imgui_text_field_focused() {
        return g_ui_imgui.text_field_focused();
    }

    int imgui_input_char(int index) {
        return g_ui_imgui.input_char(index);
    }

    int imgui_list_scroll_keys(int page_lines) {
        return g_ui_imgui.list_scroll_keys(page_lines);
    }

    float imgui_take_wheel(::rect area) {
        return g_ui_imgui.take_wheel(area);
    }

    vec2i imgui_mouse_pos() {
        return g_ui_imgui.mouse_pos();
    }

    bool imgui_key_pressed(int key, bool repeat) {
        return g_ui_imgui.key_pressed(key, repeat);
    }

    bool imgui_key_released(int key) {
        return g_ui_imgui.key_released(key);
    }

    int imgui_key_mods() {
        return g_ui_imgui.key_mods();
    }

    bool imgui_ui_has_mouse() {
        return g_ui_imgui.ui_has_mouse();
    }

    bool imgui_hovering_rect(vec2i pos, vec2i size) {
        return g_ui_imgui.hovering_rect(pos, size);
    }

    imgui_mouse_button_state imgui_mouse_button(int button) {
        return g_ui_imgui.mouse_button_state(button);
    }

    vec2i imgui_mouse_delta() {
        return g_ui_imgui.mouse_delta();
    }

    float imgui_mouse_wheel() {
        return g_ui_imgui.mouse_wheel();
    }

    bool imgui_mouse_valid() {
        return g_ui_imgui.mouse_valid();
    }

    bool imgui_mouse_down() {
        return g_ui_imgui.mouse_down();
    }

    bool imgui_mouse_released() {
        return g_ui_imgui.mouse_released();
    }

    bool imgui_double_clicked() {
        return g_ui_imgui.double_clicked();
    }

    imgui_button_state imgui_button(int kind, vec2i pos, vec2i size, ::rect clip, imgui_press press) {
        return g_ui_imgui.button(kind, pos, size, clip, press);
    }

    uint32_t imgui_window_begin(const char* name, bool inputs) {
        return g_ui_imgui.window_begin(name, inputs);
    }

    uint32_t imgui_hud_window_begin(const char* name, bool inputs, vec2i pos, vec2i size) {
        return g_ui_imgui.hud_window_begin(name, inputs, pos, size);
    }

    bool imgui_world_item(const char* name) {
        return g_ui_imgui.world_item(name);
    }

    uint32_t imgui_passive_window_begin() {
        return g_ui_imgui.passive_window_begin();
    }

    void imgui_window_end(uint32_t id) {
        g_ui_imgui.window_end(id);
    }

    uint32_t imgui_window_id(const char* name) {
        return ImHashStr(name);
    }

    uint32_t imgui_current_window() {
        return g_ui_imgui.current_window();
    }

    static ImGuiMouseSource mouse_source(bool touch) {
        return touch ? ImGuiMouseSource_TouchScreen : ImGuiMouseSource_Mouse;
    }

    void imgui_io_mouse_pos(vec2i p, bool touch) {
        ImGuiIO* io = g_ui_imgui.io_for_event();
        io->AddMouseSourceEvent(mouse_source(touch));
        io->AddMousePosEvent((float)p.x, (float)p.y);
    }

    void imgui_io_mouse_leave(bool touch) {
        ImGuiIO* io = g_ui_imgui.io_for_event();
        io->AddMouseSourceEvent(mouse_source(touch));
        io->AddMousePosEvent(-FLT_MAX, -FLT_MAX);
    }

    void imgui_io_mouse_button(int button, bool down, bool touch) {
        ImGuiIO* io = g_ui_imgui.io_for_event();
        io->AddMouseSourceEvent(mouse_source(touch));
        io->AddMouseButtonEvent(button, down);
    }

    void imgui_io_mouse_wheel(float dy, bool touch) {
        ImGuiIO* io = g_ui_imgui.io_for_event();
        io->AddMouseSourceEvent(mouse_source(touch));
        io->AddMouseWheelEvent(0.0f, dy);
    }

    void imgui_io_key(int key, bool down) {
        g_ui_imgui.io_for_event()->AddKeyEvent((ImGuiKey)key, down);
    }

    void imgui_io_modifiers(bool ctrl, bool shift, bool alt, bool super) {
        ImGuiIO* io = g_ui_imgui.io_for_event();
        io->AddKeyEvent(ImGuiMod_Ctrl, ctrl);
        io->AddKeyEvent(ImGuiMod_Shift, shift);
        io->AddKeyEvent(ImGuiMod_Alt, alt);
        io->AddKeyEvent(ImGuiMod_Super, super);
    }

    void imgui_io_text(const char* utf8) {
        g_ui_imgui.io_for_event()->AddInputCharactersUTF8(utf8);
    }

    void imgui_io_focus(bool focused) {
        g_ui_imgui.io_for_event()->AddFocusEvent(focused);
    }

    void imgui_shutdown() {
        g_ui_imgui.shutdown();
    }

} // namespace ui
