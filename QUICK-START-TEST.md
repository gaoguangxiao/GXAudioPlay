# iPhoneXR 音频流测试 - 快速开始

## 最简单的测试方法

我已经为您创建了最简单的测试方案，只需要3步：

### 步骤1：打开项目
1. 打开 `GXAudioPlay.xcworkspace`
2. 选择 `GXAudioPlay_Example` 目标
3. 选择 iPhoneXR 作为运行设备

### 步骤2：运行应用
1. 点击 Xcode 的运行按钮（▶️）
2. 等待应用安装到 iPhoneXR
3. 应用启动后，您将看到测试界面

### 步骤3：运行测试
1. 点击 **"🎵 运行1分钟音频流测试"** 按钮
2. 测试将在后台运行
3. 查看 Xcode 控制台输出（⌘ + ⇧ + C）

## 测试内容

### 1分钟音频流测试
- 生成并播放60秒的测试音频
- 频率从 440Hz 变化到 540Hz
- 实时监控播放状态
- 完整的错误处理

### 完整iPhoneXR测试套件
- 基本音频流功能测试
- 1分钟长时间流测试
- 多格式兼容性测试
- 缓冲区压力测试

## 查看测试结果

### 在应用界面中查看
- 实时日志显示
- 测试进度提示
- 完成状态确认

### 在Xcode控制台查看（重要！）
1. 打开 Xcode 控制台：**⌘ + ⇧ + C**
2. 查看详细的测试输出：
   - 测试开始和结束时间
   - 音频数据生成进度
   - 播放状态变化
   - 错误和警告信息
   - 性能指标

## 预期输出示例

在Xcode控制台中，您应该看到类似这样的输出：

```
[10:35:25] 开始1分钟音频流测试...
[10:35:25] 音频格式配置: 44.1kHz 立体声 Float32
[10:35:25] 开始播放...
[10:35:25] 进度: 0.0% - 频率: 440Hz
[10:35:30] 进度: 8.3% - 频率: 476Hz
[10:35:35] 进度: 16.7% - 频率: 512Hz
[10:36:25] 进度: 100.0% - 频率: 540Hz
[10:36:25] 音频数据生成完成
[10:36:30] 播放停止
[10:36:30] 1分钟音频流测试完成
[10:36:30] 测试结果: 成功
```

## 故障排除

### 如果编译仍然有错误
请尝试以下步骤：

1. **清理项目**：
   - Product → Clean Build Folder (⇧ + ⌘ + K)
   - 重新编译：⌘ + B

2. **检查依赖**：
   ```bash
   cd /Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/Example
   pod install
   ```

3. **使用最简单的文件**：
   - 只保留 `AppDelegate.swift` 和 `MinimalViewController.swift`
   - 删除其他可能引起冲突的文件

### 如果测试没有输出
1. 确保选择了正确的运行设备（iPhoneXR）
2. 检查Xcode控制台是否打开
3. 查看是否有错误信息

## 文件说明

### 必需的文件
```
Example/GXAudioPlay/
├── AppDelegate.swift              # 应用入口
└── MinimalViewController.swift    # 测试界面
```

### 测试类文件（已存在）
```
GXAudioPlay/Classes/
├── GXAudioStreamPlayer.swift      # 音频流播放器
├── GXAudioStreamTest.swift        # 1分钟测试
└── GXAudioStreamiPhoneTest.swift  # iPhoneXR测试套件
```

## 联系方式

如果问题仍然存在，请提供：
1. Xcode版本号
2. 具体的错误信息截图
3. 控制台输出截图

联系方式：
- 邮箱：gaoguangxiao125@sina.com
- GitHub Issues: [https://github.com/gaoguangxiao/GXAudioPlay/issues](https://github.com/gaoguangxiao/GXAudioPlay/issues)