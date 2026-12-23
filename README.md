# 蓝调 3.1 · 小米智能音箱 Pro

## iPhone 网页版（PWA）

[网页源码](./pwa/) 可单独部署到 HTTPS 静态服务器，无需安装 IPA。用 Safari 打开已部署的网页，选择「分享」→「添加到主屏幕」→「作为网页 App 打开」。首次从桌面启动时请保持联网，在设置中查看离线缓存状态。

- 通过三个平台的官网搜索歌曲，也可粘贴 HTTPS 分享链接。平台登录、会员和播放由对应平台处理。App 跳转可能受浏览器限制。
- 本地播放器包含 48 秒原创试听曲《蓝色时分》。导入的音频保存到当前浏览器的 IndexedDB，受设备空间和浏览器清理策略影响。请保留源文件，尽量在添加到主屏幕后导入。
- 在 iPhone 上配对蓝牙音箱。网页只使用系统音频输出。遥控页按名称调用已创建的米家场景快捷指令，需要在手机上确认。蓝调口令使用文本或键盘听写，不会接收音箱话筒输入。
- 开发时可在仓库根目录运行 `python3 -m http.server 8000 --directory pwa`，打开 `http://localhost:8000/`。部署时复制整个 pwa 目录，保留相对路径。修改静态资源后更新 sw.js 的缓存版本并重新部署。GitHub 中的源码和独立托管的站点不会自动同步。

## 原生 iOS 版

这版在“找音乐”页接入网易云音乐、QQ 音乐和酷狗音乐的官方网页与应用入口。蓝调没有账号系统。播放、登录和会员权益由对应音乐平台处理。iPhone 是播放源，连接音箱后无需电脑常开。此版不含平台曲库 SDK、会员直连、歌单同步或音箱独立的 Wi-Fi 点播。

## 蓝调模式

进入口令为「小爱同学，蓝调模式。」。音箱仍由小米原生系统唤醒。当前应用只能接收手机上提交的文本，没有来自 OH2P 的转发通道，不改变音箱默认播放器。

- 在 iPhone 顶部展开「蓝调口令」，使用键盘听写或输入整句，点「执行」。也可直接点「进入模式」。检测到「蓝调模式」或「小爱同学，蓝调模式。切换到我的自研系统」也可以进入。不会根据任意包含关键词的句子进入。
- 进入后在同一口令框说「切换到网易云」「切换到 QQ 音乐」「切换到酷狗音乐」或「搜索晴天」。搜索打开所选平台网页，播放仍需在平台上操作。退出请说「退出蓝调模式」或点「退出」。再次启动进程默认为关闭。
- 在 iPhone 快捷指令中可添加蓝调的「进入蓝调模式」「退出蓝调模式」动作，或将系统「听写文本」输出传入「执行蓝调口令」。这些是手机上的动作，无法直接把小爱唤醒事件传入手机。
- 若将来使用小米自定义技能，须验证设备、开发者资格、调用词及授权回调。官方技能可能要求加「打开」等前缀。此版不收集音箱录音或对话记录。

## 用 Windows 和 iPhone 安装

1. 在 GitHub 仓库的 Actions 中选择 Build iPhone IPA，点 Run workflow。只有手动触发才会构建。私有仓库会使用 GitHub Actions 的 macOS 额度，请先查看账户余量。
2. 运行成功后，在本次运行的 Artifacts 栏下载 BlueRoom-iPhone-unsigned，解压得到 BlueRoom-unsigned.ipa。产物保留 7 天。Code 菜单里的 Download ZIP 只包含源码。
3. IPA 需要签名。可按 [AltStore Classic 的 Windows 说明](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows) 在电脑上配置 AltServer 和手机上的 AltStore。用 iPhone「文件」保存解压后的 IPA，在 AltStore 的 My Apps 点加号选取并签名安装。个人签名需要定期刷新，日常播放不需要电脑常开。
4. 不要向 GitHub 上传 Apple 账号密码、证书或私钥。工作流不要求配置 Apple 凭据。

## 直接使用 Xcode 工程

1. 将整个 BlueRoom3 文件夹复制到 Mac，打开 BlueRoom.xcodeproj。使用带有 iOS 16 或更高版本 SDK 的 Xcode，建议 Xcode 15 以上。
2. 选择 BlueRoom 目标，在 Signing & Capabilities 中设置自己的 Team 和唯一 Bundle Identifier。默认标识仅供示例。
3. 连接 iPhone 并在 Xcode 中选择设备运行。模拟器可以检查界面，蓝牙输出和第三方 App 唤起请用真机验证。此包为源代码，未含签名 IPA。

## 三种找歌方式

- 搜歌。输入歌名或歌手，选择平台，点搜索。系统内置 Safari 页面加载平台官网。留空时打开首页。下次启动保留上次选的平台。
- 打开 App。网页不能播放、跳回首页或不显示结果时，点“复制关键词并打开 App”，再在对应 App 搜索框粘贴。此按钮会替换剪贴板内容，关键词限本机使用，设置 3 分钟有效期。没有关键词时只尝试启动平台。系统不能打开应用时尝试网页。部分版本可能只打开主页。
- 分享链接。从平台复制歌曲或歌单的 HTTPS 分享文案，在“找音乐”手动粘贴。确认识别的平台及域名后点“打开分享链接”。若系统未匹配相应 App，回到内置网页。支持 music.163.com、163cn.tv、y.qq.com、kugou.com 及其子域。短链接跳转及内容由平台提供，仅打开可信分享。

## 输出和控制

在 iPhone 蓝牙设置中连接 OH2P，在控制中心确认音频输出名称，先调低音量，再在平台播放。第三方音乐由相应平台或 iOS 控制中心切歌。蓝调的“蓝牙播放”页仅管理从“文件”导入的本地歌曲，离开此页会暂停本地歌曲。“音箱遥控”页沿用可选的米家场景快捷指令，须先在快捷指令中验证后绑定，不用于控制第三方音乐 App。

## 验证

已在 Windows 上解析 Swift 语法与 Xcode 工程文件，检查 21 组搜索网址模板。三个平台官网搜索入口以 Beyond 作为样例均有 HTTP 200 响应。HTTP 状态不保证页面渲染、App 跳转或播放成功。编译与口令测试结果以对应 GitHub Actions 运行记录为准。尚未进行实机测试。

在 macOS 上可于本目录运行以下命令测试真实 Swift 编码和分享链接解析逻辑。Tests 目录不属于应用目标。

```sh
swiftc BlueRoom/MusicRoute.swift Tests/main.swift -o /tmp/BlueRoomMusicTests && /tmp/BlueRoomMusicTests
xcodebuild -project BlueRoom.xcodeproj -scheme BlueRoom -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

真机验收时，逐个平台检查中文搜索、打开首页、App 已安装和未安装时的处理、粘贴该平台的真实分享文案及蓝牙音箱输出。平台的网页结构、链接及 URL Scheme 随版本可能改变。
