<div align="center">

<h1>WezTerm nightly · Windows 定制配置</h1>

**基于 [QianSong1/wezterm-config](https://github.com/QianSong1/wezterm-config) 的 Windows + nightly 定制版**

</div>

---

## 这是什么

本仓库是我 Windows 机器上正在使用的 [WezTerm](https://wezterm.org) 终端配置，运行在 **nightly 版**（`20261215-145125-d8534fdf`）上。

- 原模板：[KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config)（MIT）→ 经 [QianSong1/wezterm-config](https://github.com/QianSong1/wezterm-config) 转载（该仓库已归档，配置整合进 [abelxiaoxing/abel_config](https://github.com/abelxiaoxing/abel_config)）
- 我的配置仓库：[pangpang123p/wezterm](https://github.com/pangpang123p/wezterm)（fork + 首轮定制）
- **本仓库** = 上述配置的最新状态 + **WezTerm nightly 升级记录与脚本**（专为 Windows 旧版 conhost 问题而做）

> 为什么用 nightly？最后一个正式版 `20240203` 捆绑的旧版 conhost 会损坏鼠标事件上报通道——在 [pi](https://github.com/earendil-works/pi) 编码代理的全屏模式下表现为**滚轮失效**和**输入框冒出数字残片**。升级 nightly 后全部解决，详见 [docs/upgrade-nightly.md](./docs/upgrade-nightly.md)。

## 与原模板的改动

### 字体（`config/fonts.lua`）

- 字体：`JetBrainsMono NF` → `JetBrainsMono Nerd Font Mono`
- 字号：mac 12 / 其他 9 → mac 17 / 其他 14
- 新增中文字体回退 `Noto Sans CJK SC`（`wezterm.font_with_fallback`），解决中文显示

### 外观（`config/appearance.lua` + `events/`）

- `window_decorations = "RESIZE"`：隐藏标题栏窗口按钮（新增跨平台标题按钮样式函数备用）
- 启用背景壁纸 `backdrops/dark.png`（Contain 居中 + `#1A1B26` 半透明色层，原模板中此段被注释）
- 配色统一调整为蓝绿色系：标题栏/状态栏/标签页背景 `#181825` → `#0F2536`，活动标签 `#6F8C36` → `#3A854B`，滚动条拇指 `#34354D`
- `win32_system_backdrop = "Acrylic"` 仅在 Windows 平台启用
- 终端配色与注释汉化（`colors/custom.lua`、`config/general.lua` 等）

### 快捷键（`config/bindings.lua`）

| 按键 | 作用 |
|---|---|
| `Ctrl+Shift+T` | 新建标签页（改为 Ctrl+Shift 修饰，避免与 Claude Code 等 TUI 工具冲突） |
| `Ctrl+W` | 关闭标签页 |
| `Alt+H` / `Alt+L` | 左/右切换标签页 |
| `Alt+1` ~ `Alt+9` | 直达第 1~9 个标签页 |
| `Ctrl+0` | 重置字号 |

修饰键方案改为 `SUPER = CTRL`、`SUPER_REV = CTRL|SUPER`（原模板 Windows 下用 ALT）；移除了窗格管理（缩放/关闭/方向键调整）与 `resize_font`/`resize_pane` key_tables 等不用的绑定。

### 域与启动菜单（`config/domains.lua` + `config/launch.lua`）

- SSH 域的密钥路径改为动态获取用户主目录（`os.getenv("USERPROFILE")/.ssh/id_rsa`），删除示例主机
- Windows 默认 shell：`powershell` → `pwsh`（PowerShell 7）；Git Bash 用 PATH 中的 `bash`（不再硬编码安装路径）；精简启动菜单
- macOS/Linux 默认 shell：`zsh --login`

## 目录结构

```
├── wezterm.lua            # 入口
├── config/                # appearance / bindings / domains / fonts / general / launch
├── colors/custom.lua      # catppuccin mocha 变体配色
├── events/                # 标签标题 / 右侧状态栏 / 新标签按钮
├── utils/                 # platform / math
├── backdrops/             # 背景壁纸
├── docs/upgrade-nightly.md    # ★ 20240203 → nightly 升级记录（含静默安装的坑）
├── scripts/wezterm-upgrade.ps1 # ★ 一键升级脚本（备份/安装/PATH/验证）
└── LICENSE                # MIT（原作者 Kevin Silvester）
```

## 使用方法

### 1. 安装 WezTerm nightly

- 从 <https://github.com/wez/wezterm/releases/tag/nightly> 下载 `WezTerm-nightly-setup.exe`
- 安装后按 [docs/upgrade-nightly.md](./docs/upgrade-nightly.md) 校验与验证

### 2. 安装本配置

1. 下载本仓库（Clone 或 Download ZIP）
2. 将仓库内容放入 `%USERPROFILE%\.config\wezterm`（例如 `C:\Users\你的用户名\.config\wezterm`）
3. 启动 WezTerm 即自动加载（`automatically_reload_config = true`，改配置保存即生效）

### 3. 依赖

- 字体：[JetBrainsMono Nerd Font Mono](https://www.nerdfonts.com/)、[Noto Sans CJK SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC)

## 截图

![screenshot](./screenshots/screenshot-1.png)

![screenshot](./screenshots/screenshot-2.png)

## License

配置基于 [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config)（MIT）修改，随仓库保留原 [LICENSE](./LICENSE)。
