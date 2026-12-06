# YLDM Scoop Bucket

[![Validate and install](https://github.com/yldm-ai/scoop-bucket/actions/workflows/ci.yml/badge.svg)](https://github.com/yldm-ai/scoop-bucket/actions/workflows/ci.yml)

通过 [Scoop](https://scoop.sh) 安装、更新 yldm-ai 的 Windows 桌面软件。

```powershell
scoop bucket add yldm https://github.com/yldm-ai/scoop-bucket
scoop install yldm/dr-reader yldm/dr-music yldm/dr-dict
```

也可以按需只安装其中一个。支持 Windows 10/11 x64，需要 [Microsoft Edge WebView2 Evergreen Runtime](https://developer.microsoft.com/microsoft-edge/webview2/)（Windows 11 通常自带）。安装会创建开始菜单快捷方式及命令行入口。

| 软件 | 用途 | 数据目录 |
| --- | --- | --- |
| [DR Reader](https://github.com/yldm-ai/dr-reader) | EPUB 阅读、书库、笔记 | `%LOCALAPPDATA%/DRReader` |
| [DR Music](https://github.com/yldm-ai/dr-music) | 本地音乐、歌词、歌单 | `%APPDATA%/DR Music` |
| [DR Dict](https://github.com/yldm-ai/dr-dict) | 本地词典、弹窗查词 | `%LOCALAPPDATA%/DRDict` |

更新前退出应用，包括 DR Dict 的托盘进程，然后运行：

```powershell
scoop update
scoop update dr-reader dr-music dr-dict
```

应用继续使用上述默认数据目录，已有书库、阅读进度、笔记、歌单、词典索引和设置可直接沿用。通过 `--data-dir` 使用自定义数据目录的用户，请继续使用原参数。桶不会移动或删除用户数据，卸载也保留 AppData；不需要使用 Scoop `persist` 把数据迁到安装目录。

DR Reader 调用 DR Dict 前，先启动一次 Scoop 安装的 DR Dict，让它登记当前安装位置。本桶提供普通未签名的 DR Dict 便携版；需要 uiAccess 的用户请参考其项目说明。

## 发布与维护

本桶引用各项目的正式 GitHub Release，不重新打包程序。维护方式参考 [ScoopInstaller/BucketTemplate](https://github.com/ScoopInstaller/BucketTemplate)（Unlicense）、[ScoopInstaller/GithubActions](https://github.com/ScoopInstaller/GithubActions)（MIT）及官方 Extras 的便携应用 manifest；三个 manifest 按各项目的压缩包结构独立编写。

`Update manifests` 每四小时检查一次最新正式 Release，也支持手动运行。使用仓库自带的 `GITHUB_TOKEN` 提交版本和 SHA256 更新，无需额外个人令牌。定时任务可能受 GitHub 调度延迟影响；长期无活动的公共仓库可能被 GitHub 暂停定时任务，届时在 Actions 中重新启用。

发布时保持以下资产命名规则，并在上传 ZIP 和校验文件后再正式发布 Release（建议先创建 draft）：

| 项目 | Tag | ZIP |
| --- | --- | --- |
| dr-reader | `v<版本>` | `DRReader-v<版本>-windows-x64.zip`（内部根目录 `DRReader/`） |
| dr-music | `v<版本>` | `DR-Music-<版本>-Windows-x64.zip`（程序在 ZIP 根目录） |
| dr-dict | `v<版本>` | `DR-Dict-v<版本>-win-x64-portable.zip`（程序在 ZIP 根目录） |

每个 Release 附带 `SHA256SUMS.txt`，格式为 `<SHA256>  <ZIP 文件名>`。预发布版不会被 `checkver: github` 选中；改变资产命名或目录结构时需同步调整 manifest。Scoop 使用 manifest 的固定 SHA256 校验下载。

本地检查（PowerShell 7，已安装 Scoop）：

```powershell
./bin/test.ps1
./bin/checkver.ps1
./bin/checkver.ps1 -Update
```

CI 检查 manifest schema、真实 Release ZIP 的校验值、目录结构和更新 URL，并在干净的 Windows runner 上实际安装三个软件、检查命令入口与快捷方式。由 `GITHUB_TOKEN` 提交的自动更新不会触发新的 push CI；必要时可手动运行 `Validate and install`。

桶内配置采用 MIT 许可证。应用各自遵循其上游许可证：DR Music 为 AGPL-3.0，DR Dict 为 GPL-3.0；DR Reader 当前未声明项目级许可证，因此 manifest 标注 `Unknown`，不代表对该应用授予新的许可。
