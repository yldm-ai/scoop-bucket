# YLDM Scoop Bucket

[![Validate and install](https://github.com/yldm-ai/scoop-bucket/actions/workflows/ci.yml/badge.svg)](https://github.com/yldm-ai/scoop-bucket/actions/workflows/ci.yml)

通过 [Scoop](https://scoop.sh) 安装、更新 yldm-ai 的 Windows 桌面软件。

```powershell
scoop bucket add yldm https://github.com/yldm-ai/scoop-bucket
scoop install yldm/dr-reader yldm/dr-music yldm/dr-dict
scoop install yldm/directkeycast yldm/ndx
```

也可以按需只安装其中一个。支持 Windows 10/11 x64。三个 DR 应用需要 [Microsoft Edge WebView2 Evergreen Runtime](https://developer.microsoft.com/microsoft-edge/webview2/)（Windows 11 通常自带）；DirectKeycast 0.0.2 需要 Microsoft Visual C++ 2015–2022 x64 Runtime（可通过 `scoop bucket add extras`、`scoop install extras/vcredist2022` 安装）；Ndx 会自动安装 `main/neovim`。安装会创建开始菜单快捷方式及命令行入口。

| 软件 | 用途 | 数据目录 |
| --- | --- | --- |
| [DR Reader](https://github.com/yldm-ai/dr-reader) | EPUB 阅读、书库、笔记 | `%LOCALAPPDATA%/DRReader` |
| [DR Music](https://github.com/yldm-ai/dr-music) | 本地音乐、歌词、歌单 | `%APPDATA%/DR Music` |
| [DR Dict](https://github.com/yldm-ai/dr-dict) | 本地词典、弹窗查词 | `%LOCALAPPDATA%/DRDict` |
| [DirectKeycast](https://github.com/yldm-ai/DirectKeycast) | 键盘、鼠标输入浮层 | 0.0.2 为旧版，无持久化设置；当前源码使用 `%LOCALAPPDATA%/DirectKeycast` |
| [Ndx](https://github.com/yldm-ai/Ndx) | 原生 Neovim 图形客户端 | `%LOCALAPPDATA%/Ndx`；Neovim 使用原有配置 |

更新前退出应用，包括 DR Dict 和 DirectKeycast 的托盘进程，然后运行：

```powershell
scoop update
scoop update dr-reader dr-music dr-dict
scoop update directkeycast ndx
```

应用继续使用上述默认数据目录，已有书库、阅读进度、笔记、歌单、词典索引和设置可直接沿用。通过 `--data-dir` 使用自定义数据目录的用户，请继续使用原参数。桶不会移动或删除用户数据，卸载也保留 AppData；不需要使用 Scoop `persist` 把数据迁到安装目录。

DR Reader 调用 DR Dict 前，先启动一次 Scoop 安装的 DR Dict，让它登记当前安装位置。本桶提供普通未签名的 DR Dict 便携版；需要 uiAccess 的用户请参考其项目说明。

## 发布与维护

本桶引用各项目的 GitHub Release，不重新打包程序。DR 应用和 DirectKeycast 跟踪正式版；Ndx 当前仅发布预发布版，因此其清单通过 GitHub Releases API 跟踪最新公开 Release（包括预发布版），不改变上游发布状态。DirectKeycast 暂时提供已发布的 0.0.2，不包含当前源码中的新设置界面和本地未提交修改。

维护方式参考 [ScoopInstaller/BucketTemplate](https://github.com/ScoopInstaller/BucketTemplate)（Unlicense）、[ScoopInstaller/GithubActions](https://github.com/ScoopInstaller/GithubActions)（MIT）及官方 Extras 的便携应用 manifest（包括 `nvy.json` 的单 EXE 分发）；各 manifest 按项目的实际产物结构独立编写。

`Update manifests` 每四小时按上述规则检查一次 Release，也支持手动运行。使用仓库自带的 `GITHUB_TOKEN` 提交版本和 SHA256 更新，无需额外个人令牌。定时任务可能受 GitHub 调度延迟影响；长期无活动的公共仓库可能被 GitHub 暂停定时任务，届时在 Actions 中重新启用。

发布时保持以下资产命名规则，并在上传 ZIP 和校验文件后再正式发布 Release（建议先创建 draft）：

| 项目 | Tag | 发布资产 |
| --- | --- | --- |
| dr-reader | `v<版本>` | `DRReader-v<版本>-windows-x64.zip`（内部根目录 `DRReader/`） |
| dr-music | `v<版本>` | `DR-Music-<版本>-Windows-x64.zip`（程序在 ZIP 根目录） |
| dr-dict | `v<版本>` | `DR-Dict-v<版本>-win-x64-portable.zip`（程序在 ZIP 根目录） |
| DirectKeycast | `<版本>`（无 `v`） | `directkeycast.exe` |
| Ndx | `v<版本>` | `Ndx-v<版本>-portable-x64.zip`（程序在 ZIP 根目录） |

三个 DR 项目的 Release 附带 `SHA256SUMS.txt`，格式为 `<SHA256>  <ZIP 文件名>`。DirectKeycast 与 Ndx 的自动更新使用 Scoop 默认机制获取 SHA256（优先使用 GitHub 发布资产的 digest，必要时下载计算），无需增加上游附件。预发布版不会被 `checkver: github` 选中；Ndx 使用前述 API 检查作为例外。改变资产命名或目录结构时需同步调整 manifest。Scoop 使用 manifest 的固定 SHA256 校验下载。

本地检查（PowerShell 7，已安装 Scoop）：

```powershell
./bin/test.ps1
./bin/checkver.ps1
./bin/checkver.ps1 -Update
```

CI 检查 manifest schema、真实 Release 产物的校验值、目录结构或 PE 架构和更新 URL，并在干净的 Windows runner 上实际安装桶内全部软件、检查命令入口与快捷方式。由 `GITHUB_TOKEN` 提交的自动更新不会触发新的 push CI；必要时可手动运行 `Validate and install`。

桶内配置采用 MIT 许可证。应用各自遵循其上游许可证：DR Music 为 AGPL-3.0，DR Dict 为 GPL-3.0，Ndx 为 MIT；DR Reader 与 DirectKeycast 当前未声明项目级许可证，因此 manifest 标注 `Unknown`，不代表对应用授予新的许可。
