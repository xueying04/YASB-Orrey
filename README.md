# YASB-Orrey

面向 Windows 11 的 YASB 3 顶栏配置，基于 [markox92 的 Orrery](https://github.com/markox92/Orrery) 和 amnweb 的 Control Center v2 定制。仓库名沿用 YASB-Orrey，组件内部保留 Orrery 原名。

## 日常操作

| 位置 | 操作 |
| --- | --- |
| 左侧星球 | 左键打开仪表盘，右键调整主题、壁纸取色和圆角 |
| 工作区 | 悬停预览 GlazeWM 分区，拖动应用图标到目标工作区 |
| 播放器 | 根据专辑封面取色，点击打开 QQ 音乐 |
| 时钟 | 打开中文日历、天气和当日待办 |
| 音量环 | 左键进入应用音量，滚轮调节总音量，右键静音 |
| 右侧电源图标 | 左键打开控制中心，右键快速添加待办 |
| 控制中心 | 管理 Wi-Fi、蓝牙和麦克风，点击网速查看流量，滚动查看待办 |

## 安装

1. 安装 [YASB](https://github.com/amnweb/yasb) 和 [GlazeWM](https://github.com/glzr-io/glazewm)。本配置在 YASB 3.0.0 上使用，工作区组件连接本机端口 6123。
2. 将仓库下载或克隆到临时目录。退出 YASB，把原有的 `%USERPROFILE%\.config\yasb` 文件夹改名备份。
3. 在仓库根目录打开 PowerShell，运行 `.\install.ps1`。脚本仅安装到空目录，使用 Windows 自带的 64 位 .NET Framework C# 编译器构建辅助程序。也可以指定 `-Destination` 测试安装。
4. 启动 YASB。还原时退出 YASB，移走新配置并恢复原文件夹。

## 本机设置

- QQ 音乐默认路径为 `D:/QQMusic/QQMusic.exe`，请按需修改 `widgets/OrreryPlayer/OrreryPlayer.qml`。
- 天气城市、壁纸目录和主题偏好在本机设置。待办写入 `todo.ini`，不随仓库同步。
- 网络监控页面会检测本地网关延迟。微信菜单定位、窗口还原和网关延迟均附 C# 源码。
- 任务栏辅助程序为可选功能，安装脚本不会隐藏系统任务栏或注册自启动。
- 仅包含 YASB 配置，不包含 GlazeWM 配置、第三方应用或壁纸。

## 维护

仓库维护者在 main 分支双击 `sync.bat`，即可提交并推送已跟踪文件的修改和删除。新文件需检查后手动加入并提交。已有暂存修改、分支不符或远程地址不符时脚本会停止。推送失败时本地提交保留，解决登录或网络问题后可以重新运行。

本项目保留上游作者与组件标识，相关作品的使用条件以各自上游说明为准。
