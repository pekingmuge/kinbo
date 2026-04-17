# SuperKeyboard

一款 macOS 菜单栏应用，为键盘敲击提供音效反馈。

## 功能特性

### 核心功能
- **全局键盘监听**：通过 Quartz Event Tap 监听系统级键盘事件
- **多层音效系统**：每个按键触发多个声音层（attack、body、resonance、release）
- **音频混音**：多层声音叠加播放，打造丰富的听觉体验

### 声音系统
- **多层声音结构**：
  - `attack` - 敲击层
  - `body` - 主体层
  - `resonance` - 共振层（可选）
  - `release` - 回弹层

- **随机化参数**：
  - 音量随机（±10%）
  - 音高随机（±3%）
  - 延迟随机（0-10ms）

- **多音效支持**：每个声音层可包含多个音频样本，随机选择播放

### 预置音效配置

| 配置文件 | 描述 |
|---------|------|
| Keychron | 低频 thock，短促干净 |
| Typewriter | 金属感，包含回响，Enter 键特殊音效 |
| Alpaca | 机械键盘样本 |
| Apex Pro TKL v2 | 罗技旗舰键盘音效 |
| Banana Split | 平衡型机械轴音效 |
| G502x Wireless | 罗技鼠标音效 |
| Gateron Black Ink | 红轴机械键盘音效 |
| Gateron Red Ink | 红轴机械键盘音效 |
| Holy Panda | 熊猫轴机械键盘音效 |
| iOS | iOS 键盘风格 |
| Logitech G915 TKL Brown | 罗技矮轴键盘音效 |
| MX Black | Cherry 黑轴 |
| MX Blue | Cherry 青轴 |
| MX Brown | Cherry 茶轴 |
| MX Speed Silver | Cherry 银轴（快银） |
| NK Cream | NK Cream 轴 |
| Opera GX | 游戏键盘风格 |
| Telios V2 | 定制机械键盘音效 |

## 技术架构

### 模块设计

```
SuperKeyboard/
├── AppDelegate.swift          # 应用入口，权限检查
├── EventTapManager.swift     # 全局键盘/鼠标事件监听
├── SoundEngine.swift          # 核心音频引擎
├── SoundProfile.swift         # 声音配置管理
├── SoundLayer.swift           # 单层声音定义
├── AudioPlayerPool.swift      # 音频播放池
├── StatusBarController.swift  # 菜单栏控制器
├── SettingsStorage.swift      # 设置持久化
├── LaunchAtLogin.swift        # 开机启动管理
├── SuperKeyboardApp.swift     # SwiftUI 应用入口
└── ContentView.swift          # SwiftUI 设置界面
```

### 核心组件

- **SoundEngine**：管理音频播放，协调 AudioPlayerPool
- **AudioPlayerPool**：复用 AVAudioPlayerNode，控制最大并发数
- **EventTapManager**：基于 CGEventTapCreate 的全局事件监听
- **SoundProfile**：YAML 配置文件驱动的音效方案

## 性能优化

- 启动时预加载所有音频文件
- 复用 AudioPlayerNode 避免频繁创建对象
- 最大并发音频数限制（10个）
- 支持同时播放多个音效

## 系统要求

- macOS 10.15+
- 需要辅助功能权限（系统设置中授权）

## 权限说明

首次启动时，应用需要请求辅助功能权限以监听全局键盘事件。权限路径：

**系统设置 → 隐私与安全性 → 辅助功能 → SuperKeyboard**

## 使用方式

1. 从菜单栏点击键盘图标打开菜单
2. 选择音效配置（如 Keychron、Typewriter 等）
3. 使用键盘滑块调节键盘音效音量
4. 使用鼠标滑块调节鼠标点击音效音量
5. 点击"退出"关闭应用

## 自定义音效包

未来版本将支持加载自定义 sound pack（JSON + WAV 文件）。

## 构建项目

```bash
cd SuperKeyboard
xcodebuild -project SuperKeyboard.xcodeproj -scheme SuperKeyboard -configuration Debug build
```

## 许可证

各音效配置文件遵循其各自的 LICENSE。