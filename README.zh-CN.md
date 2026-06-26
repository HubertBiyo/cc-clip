# cc-clip — 给终端 AI CLI 用的「截图直接贴」小工具（Windows）

[English](README.md) · MIT 许可 · Windows · 无需安装运行时

在 Windows 终端里跑 Claude Code 等 AI CLI 时，**截图没法直接 Ctrl+V 贴进去**——因为这些 CLI 在 Windows 下只认剪贴板里的「文件路径」，不认 `Win+Shift+S` 放进去的「裸位图」。

cc-clip 是个常驻后台小工具：一旦发现剪贴板里有新位图，就自动把它转存成临时 png，并把该 png 的路径写进剪贴板（**同时保留原位图，不影响你往别的软件粘图**）。于是你就能：

```
Win+Shift+S 框选  →  切到 AI CLI 窗口  →  Ctrl+V
```

CLI 会自动把粘进去的路径识别成图片附件。

## 安装

1. 下载 zip（或 `git clone`）解压到任意位置
2. 双击 **`install.cmd`**

完成后即可使用，且已设为开机自启（无窗口、占用极小）。临时图存在 `%TEMP%\cc-clip`，自动清理 7 天前的。

## 卸载

双击 **`uninstall.cmd`**（停进程 + 删自启 + 清文件）。

## 说明 / 注意

- 纯本地运行，不联网、不上传任何东西。
- 工具**未做代码签名**，首次运行 SmartScreen 或杀软可能弹提示，点「仍要运行 / 允许」即可；公司 IT 有管控的话可能需要放行。
- 需要 Windows 自带的 PowerShell（5.1，系统都有），无需安装额外运行时。
- 原理：监听剪贴板 → 位图转 png → 把路径写成剪贴板文本（+文件引用），保留原位图。

## 文件

| 文件 | 作用 |
|------|------|
| `cc-clip-watch.ps1` | 监听器本体（PowerShell 5.1 `-STA`，WinForms 隐藏窗 + AddClipboardFormatListener） |
| `start-hidden.vbs` | 无窗口启动监听器（自定位，运行同目录的 ps1） |
| `install.cmd` / `install.ps1` | 安装到 `%LOCALAPPDATA%\cc-clip` + 建开机自启 + 立即启动 |
| `uninstall.cmd` / `uninstall.ps1` | 卸载 |
