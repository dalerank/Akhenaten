# Akhenaten 简体中文汉化版

> Pharaoh / Cleopatra（Impressions Games, 1999）开源重制引擎 **Akhenaten** 的简体中文版本。
> 本仓库是 [dalerank/Akhenaten](https://github.com/dalerank/Akhenaten) 的 fork，在引擎层加入了
> 中文字体支持，并附带完整的中文本地化数据。

[English summary](#english-summary) · [上游项目](https://github.com/dalerank/Akhenaten) · [问题讨论 #750](https://github.com/dalerank/Akhenaten/issues/750)

---

## 这个分支做了什么

上游已有的语言（英、德、俄、法、意等）只需要几十个带音调的拉丁字母，而中文需要 **约 2600 个汉字**。
引擎原本的字体图集（`PACK_CUSTOM_FONT`）只有 **6500 个 image id**，而字体样式有 **11 种** ——
11 × 2600 装不下，硬删字符又会截断百科长文。所以必须改引擎。

### 四步方案

1. **光栅共享** —— `font_config` 新增 `shared_raster` 与 `raster_of`。`shared_raster: true` 的样式复用 `raster_of` 源样式的图集，
   不再自己生成一份。只有 1 个样式真正生成光栅，2600 个字全部装得下。
2. **绘制时着色** —— 共享光栅下字形烘焙为白色，由 `painter::img_letter()` 按样式应用颜色，
   `font_definition` 新增 `uint32_t color`。
3. **中文断词** —— `text.cpp` 原本把「连续非空格字节」当作一个词，中文整句无法换行会溢出文本框。
   现在每个汉字 / 全角字符都作为独立词处理。
4. **Android 同步** —— `fill_font_packer_android` 同步跳过别名样式并烘焙白色。

### 顺带修掉的一个栈溢出

`game_language::decode_symbols()` 用固定容量容器中转码点列表：

```cpp
svector<bstring32, 1024> data_str;   // -> 8192
svector<uint64_t, 1024> data;        // -> 8192
```

中文包有 2707 个码点，超出 1024 会越界写入并破坏栈 —— **游戏在启动阶段直接崩溃**
（段错误）。英文/俄文等语言码点远少于 1024，所以这个缺陷一直没暴露。
任何符号数超过 1024 的语言都会踩到，属于独立于中文的健壮性问题。

---

## 内容清单

| 文件 | 行数 | 说明 |
|---|---|---|
| `src/scripts/localization/localization_base_zh.js` | 5426 | 游戏原版文本表 |
| `src/scripts/localization/localization_zh.js` | 1947 | 界面字符串 |
| `src/scripts/localization/game_messages_zh.js` | 3321 | 消息 / 帮助 / 简报 |
| `src/scripts/localization/eventmsg_zh.js` | ~600 | 事件短句 |
| `data/NotoSansSC-Regular.ttf` | — | 思源黑体（SIL OFL 1.1） |

所有表沿用其它语言的 `group/id` 与 `PHRASE_` 布局，翻译风格参照官方中文版术语。

---

## 构建

### Windows（上游支持的工具链）

需要 **Visual Studio 2022 / Build Tools**（MSVC）。

```cmd
cmake -G "Visual Studio 17 2022" -A x64 -S . -B build
cmake --build build --config Release
```

产物在 `build/Release/akhenaten.exe`。

### Linux

CI 用的是 `linux-gcc-release-make` preset（GCC + Unix Makefiles）：

```bash
sudo apt install cmake build-essential libgl1-mesa-dev libssl-dev \
                 libasound2-dev libpulse-dev meson ninja-build nasm
cmake --preset linux-gcc-release-make
cmake --build --preset linux-gcc-release-make --target akhenaten -- -j$(nproc)
```

产物在 `build/akhenaten`。

### 运行所需数据

无论哪个平台，`data/` 目录要和可执行文件同级（Linux/macOS 是小写 `data/`，
大小写敏感；Windows 用 `Data/`）：

```
akhenaten
data/
  NotoSansSC-Regular.ttf   <- 中文字体，必须有
  neucha.ttf
  pharaoh_*.sgx
  default.map
```

游戏数据仍需自备原版 Pharaoh / Cleopatra 安装目录（Steam / GOG 均可）。

> **注意**：`.github/workflows/` 里 linux / windows / bazzite 三个工作流是手工
> 拼装产物的，已在本分支补上 `NotoSansSC-Regular.ttf` 的拷贝；否则打出来的包
> 里没有中文字体，中文会显示为空白。Emscripten 未加，因为该分支本身禁用自定义 TTF。

### 启用中文

```bash
./akhenaten --language zh
```

或在「增强设置 → 语言」里选择 **中文 (简体)**。

---

## 验证情况

在 **Windows + MSVC 19.44 / Release x64** 上实测：

- `--language zh` 稳定运行，四张中文表全部加载
  （`localization_base_zh` / `localization_zh` / `eventmsg zh` / `game_messages zh`）
- 2707 个字形，无图集溢出、无 `font:` / `glyph ids` 告警
- `--language en` 行为与上游一致，无回归

**未测试**：Android、Emscripten。注意 Emscripten 分支本身强制
`use_utf_font = false`，中文在该平台不会生效。

---

## 已知取舍

为了让 2600 个汉字装进 6500 个 id，字体光栅从 3 套压缩到 1 套：

- **`FONT_SMALL_OUTLINED` 失去描边** —— 它和其它样式共用 14px 普通光栅
- **12px / 18px 样式实际都用 14px 字模** —— 行高保留（15 / 16 / 20px），
  但小字略偏饱满，大标题不会真正放大
- **粗体层次消失** —— 所有样式共用一套字重，仅靠颜色区分

要恢复描边或第二字重需要第二个字体 pak；替代方案是截断百科文本，权衡后选择了前者。
这些取舍已在 [#750](https://github.com/dalerank/Akhenaten/issues/750) 中向上游说明。

---

## 状态

- 代码已提交：`7348ac2` — *Add Simplified Chinese localization with shared CJK font atlas*
- 已向上游提出讨论：[issue #750](https://github.com/dalerank/Akhenaten/issues/750)
- 引擎改动是否合入上游，取决于作者对「字体光栅共享」这一方案的判断

本分支会尽量跟随上游 `master` 同步。

---

## 致谢

- [dalerank/Akhenaten](https://github.com/dalerank/Akhenaten) —— 引擎本体
- [Noto Sans SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC) —— 思源黑体，SIL Open Font License 1.1
- 本项目与 Impressions Games / Sierra 无关，游戏素材版权归原权利人所有

---

<a name="english-summary"></a>
## English summary

This is a fork of [Akhenaten](https://github.com/dalerank/Akhenaten) adding **Simplified Chinese**
support. Unlike the existing languages, Chinese needs ~2600 ideographs, which does not fit the
6500 image ids of `PACK_CUSTOM_FONT` once per font style (11 styles exist). The atlas is therefore
rasterised **once and shared** across styles (`font_config::raster_of`), with per-style colours
applied at draw time. CJK line breaking is added in `text.cpp`, and a **latent stack overflow** in
`game_language::decode_symbols()` (fixed-capacity `svector<..., 1024>` overflowing with 2707
codepoints) is fixed by widening both buffers to 8192.

Verified on Windows with MSVC 19.44, Release x64: `--language zh` runs stably with all four zh
tables loaded and no atlas overflow; `--language en` is unchanged.

Trade-offs: `FONT_SMALL_OUTLINED` loses its outline, 12px/18px styles use the 14px glyph bitmap,
and bold weight is lost — all styles share one raster and are distinguished by colour.

Discussed upstream in [issue #750](https://github.com/dalerank/Akhenaten/issues/750).
