# TankON iOS — IMG 独立导入版第一阶段工程

本工程采用独立导入资源包方案：`.img` 不打进 IPA，用户安装应用后可从 iPhone「文件」App 导入资源包。

## 已加入的导入流程
- 游戏界面提供「导入 IMG 资源包」按钮，并调用 iOS 文件选择器。
- 通过 ZIPFoundation 读取 `.img`（本资源包是 ZIP 容器），检查路径安全性及 `manifest.json` 格式。
- 将资源解压到应用沙盒 `Documents/TankON_ImportedResources/`，不覆盖原始用户文件。
- 成功后保存资源包，后续启动自动识别上次导入的资源。
- SpriteKit 的背景、玩家坦克和敌方坦克优先从导入资源包动态读取贴图；未导入时回退到工程内置素材。

## 资源包内容
随用户提供的 `.img` 清单标示：389 张贴图、14 个音频、251 个关卡。当前第一阶段代码接入了贴图动态读取；音频和完整关卡逻辑尚未全部接入游戏玩法。

## 用 Xcode 编译
1. 在 Mac 上解压本项目，打开 `TankONiOS/TankONiOS.xcodeproj`。
2. 首次打开时允许 Xcode 解析 Swift Package，联网下载 ZIPFoundation（最低版本 0.9.19）。
3. 在 Signing & Capabilities 选择自己的 Apple 开发者 Team，并设置唯一 Bundle Identifier。
4. 选择 iPhone 设备或模拟器，先 Build & Run 验证。
5. 需要 IPA 时，在 Xcode 中 Product → Archive，再按自己的签名方式导出。

## iPhone 使用
1. 将 `TankONiOS_Resources.img` 保存到 iPhone「文件」App。
2. 安装由本工程签名导出的 IPA 并打开游戏。
3. 点击「导入 IMG 资源包」，在文件选择器中选中该 `.img`。
4. 等待导入成功提示。资源会保存在应用沙盒中，下次启动无需重复导入。

## 限制
这是第一阶段可玩原型，不是原版 Android 游戏的完整复刻。当前仍需继续移植原版菜单、升级、技能、关卡推进、音效播放、存档及敌人 AI 等系统。IPA 必须由具备 Apple 签名环境的 Mac/Xcode 或 CI 服务构建；本环境未执行 iOS 编译。
