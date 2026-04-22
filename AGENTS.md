你是一个资深 macOS 工程师，精通 Swift、SwiftUI、AppKit、Core Audio 和系统权限机制。

请帮我开发一个 macOS 菜单栏应用（Menu Bar App），实现“键盘敲击发声”的功能，要求如下：

【一、核心功能】

1. 全局监听键盘输入（KeyDown 事件）
2. 每次按键触发声音播放
3. 声音系统支持多层结构，而不是单一音效

【二、技术要求】

1. 使用 Swift + SwiftUI
2. 使用 Quartz Event Tap（CGEventTapCreate）监听全局键盘
3. 使用 AVAudioEngine 实现低延迟音频播放
4. App 以 Menu Bar 形式运行（NSStatusBar），无 Dock 图标
5. 请求并处理 macOS 输入监控权限（Input Monitoring）

【三、声音系统设计（重点）】
实现一个 SoundEngine，支持以下结构：

* 一个按键触发多个声音层：

  * attack（敲击）
  * body（主体）
  * resonance（共振，可选）
  * release（回弹）

* 每个层包含：

  * 多个音频样本（wav 文件数组）
  * 随机选择样本播放
  * 音量随机（±10%）
  * pitch 随机（±3%）
  * 延迟随机（0–10ms）

* 最终播放为多层叠加（混音）

【四、声音风格（必须实现两个 profile）】

1. Keychron 风格：

   * 低频 thock
   * 短促、干净
   * attack 弱、body 强、release 轻

2. Typewriter 风格：

   * 金属感
   * 有 resonance（回响）
   * Enter 键触发特殊声音（ding）

【五、代码结构要求】

请按以下模块组织代码：

* AppDelegate（初始化权限、启动监听）
* EventTapManager（键盘监听）
* SoundEngine（核心逻辑）
* SoundProfile（声音配置）
* SoundLayer（单层定义）
* AudioPlayerPool（音频播放池，避免频繁创建对象）
* StatusBarController（菜单栏 UI）
* SettingsView（SwiftUI 设置界面）

【六、性能要求】

1. 所有音频文件在启动时预加载（不要每次读取磁盘）
2. 使用 AudioPlayerPool 复用 AVAudioPlayerNode
3. 支持同时播放多个音效（避免阻塞）
4. 控制最大并发音频数量（避免爆音）

【七、权限处理】

1. 检测输入监控权限（CGPreflightListenEventAccess）
2. 如果未授权，引导用户前往系统设置开启
3. 提供清晰提示 UI

【八、UI 要求】

1. 菜单栏图标（⌨️）
2. 点击展开菜单：

   * 切换音效（Keychron / Typewriter）
   * 开关声音
   * 退出应用
3. 使用 SwiftUI 构建设置界面

【九、扩展能力（代码需预留接口）】

* 支持未来加载自定义 sound pack（JSON + wav）
* 支持不同按键不同声音（如 space / enter）
* 支持音量控制

【十、输出要求】

请输出：

1. 完整可运行的 Swift 项目代码（分文件展示）
2. 每个文件提供清晰代码
3. 提供必要注释（但不要过度解释）
4. 代码结构清晰，可直接复制到 Xcode 运行

请优先保证代码结构清晰、可扩展，而不是最简实现。
