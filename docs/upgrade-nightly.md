# WezTerm nightly 升级记录（Windows）

> 记录从最后一个正式版升级到 nightly 的完整过程、遇到的问题与解决办法。
> 升级日期：2026-12-16

## 一、为什么要升级

| 项目 | 升级前 | 升级后 |
|---|---|---|
| WezTerm 版本 | `20240203-110809-5046fc22`（最后的正式版，2024-02 后停止发版） | nightly `20261215-145125-d8534fdf` |
| conhost | WezTerm 20240203 及更早版本捆绑的是**旧版** conhost | nightly 捆绑**当前版** conhost |

旧版 conhost 带来的两个实际问题（在 [pi 编码代理](https://github.com/earendil-works/pi) 的全屏模式下使用时暴露）：

1. **鼠标滚轮失效**：pi 默认运行在全屏（fullscreen）模式，由 pi 自己接管滚轮滚动（鼠标事件通过 SGR mouse report 转义序列在终端与程序间传递）。旧版 conhost 会损坏这条鼠标上报通道，导致滚轮完全无法滚动会话记录。
2. **输入框冒出数字残片**：损坏的鼠标坐标序列残片（如 `626`）被当作普通文字泄漏进输入框。这是 pi 官方文档中点名的已知问题（[pi#10717](https://github.com/earendil-works/pi/issues/10717)：*"Fragments such as 79 or 55 appear in the prompt — WezTerm 20240203 — Use WezTerm nightly"*）。

## 二、升级结果

升级到 nightly 后实测：

- ✅ pi 全屏模式滚轮滚动恢复正常
- ✅ 输入框不再出现数字残片
- ✅ 配置文件（`%USERPROFILE%\.config\wezterm`）完全不受影响

## 三、升级方式

### 安装包

- 官方 nightly 发布页：<https://github.com/wez/wezterm/releases/tag/nightly>
- Windows 资产：`WezTerm-nightly-setup.exe`（安装器）+ `.sha256` 校验文件
- 下载后校验（`certutil -hashfile WezTerm-nightly-setup.exe SHA256`，比对 `.sha256` 内容）

### 一键升级脚本

本仓库提供 [`scripts/wezterm-upgrade.ps1`](../scripts/wezterm-upgrade.ps1)，功能：

1. 自动请求管理员权限（更新系统 PATH 需要）
2. 关闭正在运行的 WezTerm
3. 把旧安装目录改名为 `WezTerm-20240203-backup`（备份）
4. 静默安装 nightly（NSIS 参数 `/S /D=<目标目录>`）
5. 把系统 PATH 里的旧 WezTerm 路径替换为新路径
6. 输出新版本号验证

运行方式（在 WezTerm 外执行，因为脚本会关闭 WezTerm）：

```powershell
powershell -ExecutionPolicy Bypass -File wezterm-upgrade.ps1
```

> 脚本里的安装目录、备份目录名、下载路径按需修改（已按本机实际情况硬编码）。

### ⚠️ 静默安装的坑：`/D=` 会被注册表里的旧安装位置覆盖

WezTerm 的 NSIS 安装器在**静默模式（`/S`）**下会读取注册表中旧版记录的安装位置
（`HKLM\...\Uninstall` 项的 `InstallLocation`），并覆盖命令行传入的 `/D=<目录>` 参数：

- 本机实测：脚本指定 `/D=D:\othersoftware\weztermWin\wezterm-nightly`，
  结果安装器把新版装回了旧目录 `D:\othersoftware\weztermWin\WezTerm`
- 现象：指定的目录是空的，旧目录的修改时间变成了安装时刻
- 解决：直接接受"装回旧目录"（PATH 本来就指向它，反而无需改 PATH）；
  或者先清理注册表中的旧卸载项再用 `/D=`；或者改用便携版
  `WezTerm-windows-nightly.zip` 解压到任意目录（完全可控）

### 目录布局（本机实际）

```
D:\othersoftware\weztermWin\
├── WezTerm\                      # nightly 安装目录（安装器实际落点）
├── WezTerm-20240203-backup\      # 旧版完整备份（确认稳定后可删）
└── wezterm-nightly\              # 预留目录（静默安装坑导致未使用，可删）
```

配置目录（升级不受影响）：

```
%USERPROFILE%\.config\wezterm\     # 即 C:\Users\<用户名>\.config\wezterm
```

## 四、升级后的验证清单

- [ ] `wezterm --version` 显示 nightly 构建号（如 `20261215-145125-d8534fdf`）
- [ ] pi 全屏模式滚轮滚动正常
- [ ] `/resume` 等弹层操作后输入框无数字残片
- [ ] pi 内 `Ctrl+Home` 跳到会话最开头、`Ctrl+End` 回到底部
- [ ] 字体、配色、背景壁纸与升级前一致（配置目录未动）

## 五、相关链接

- WezTerm 安装文档：<https://wezterm.org/installation>
- pi 的 Windows 已知问题表：<https://github.com/earendil-works/pi-coding-agent/blob/main/docs/windows.md>
- 本仓库：Windows + nightly 定制配置（基于 [QianSong1/wezterm-config](https://github.com/QianSong1/wezterm-config)，原作者 [KevinSilvester/wezterm-config](https://github.com/KevinSilvester/wezterm-config)）
