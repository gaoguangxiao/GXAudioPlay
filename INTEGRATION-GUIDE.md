# GXAudioPlay 音频流功能集成指南

## 概述

本指南详细说明如何将 GXAudioPlay 的音频流功能集成到您的 iOS 应用中。

## 1. 安装

### 使用 CocoaPods

在 Podfile 中添加：

```ruby
pod 'GXAudioPlay', '~> 0.9.0'
```

运行：
```bash
pod install
```

### 手动集成

1. 将 `GXAudioPlay` 文件夹复制到您的项目中
2. 添加以下框架到项目设置：
   - AVFoundation.framework
   - AudioToolbox.framework
3. 确保启用 Swift 5.0+

## 2. 基本集成

### 2.1 导入模块

```swift
import GXAudioPlay
```

### 2.2 创建音频流播放器

```swift
class AudioStreamManager {
    private var streamPlayer: GXAudioStreamProtocol?
    
    func setupAudioStream() {
        // 创建音频流播放器
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        
        // 配置音频格式
        streamPlayer?.configureAudioFormat(sampleRate: 44100, 
                                          channels: 2, 
                                          format: .pcmFormatFloat32)
        
        // 设置事件回调
        streamPlayer?.playEventsBlock = { [weak self] event in
            self?.handlePlayEvent(event)
        }
    }
    
    private func handlePlayEvent(_ event: PTAudioPlayerEvent) {
        // 处理播放事件
    }
}
```

## 3. 使用场景

### 3.1 实时语音播放

```swift
class VoiceChatPlayer {
    private let streamPlayer: GXAudioStreamProtocol
    
    init() {
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 16000, 
                                         channels: 1, 
                                         format: .pcmFormatInt16)
    }
    
    func receiveVoicePacket(_ packet: Data) {
        // 接收语音数据包并播放
        streamPlayer.appendAudioData(packet)
    }
    
    func stopPlayback() {
        streamPlayer.stop()
    }
}
```

### 3.2 网络音频流播放

```swift
class NetworkStreamPlayer {
    private var streamPlayer: GXAudioStreamProtocol?
    private var networkManager: GXNetworkAudioStreamManager?
    
    func playStream(url: String) {
        guard let streamURL = URL(string: url) else { return }
        
        // 创建播放器
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        streamPlayer?.configureAudioFormat(sampleRate: 44100, 
                                          channels: 2, 
                                          format: .pcmFormatFloat32)
        
        // 创建网络管理器
        networkManager = GXNetworkAudioStreamManager()
        networkManager?.startNetworkStream(from: streamURL, 
                                          player: streamPlayer!)
    }
    
    func stopStream() {
        networkManager?.stopNetworkStream()
        streamPlayer?.stop()
    }
}
```

### 3.3 音频数据处理

```swift
class AudioProcessor {
    func processAndPlayAudio(_ rawData: Data) {
        // 创建音频流播放器
        let streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 48000, 
                                         channels: 2, 
                                         format: .pcmFormatFloat32)
        
        // 处理音频数据（例如：降噪、均衡等）
        let processedData = processAudioData(rawData)
        
        // 播放处理后的音频
        streamPlayer.appendAudioData(processedData)
    }
    
    private func processAudioData(_ data: Data) -> Data {
        // 实现音频处理逻辑
        return data
    }
}
```

## 4. 配置选项

### 4.1 音频格式配置

支持多种音频格式配置：

```swift
// 标准CD质量
streamPlayer.configureAudioFormat(sampleRate: 44100, 
                                 channels: 2, 
                                 format: .pcmFormatFloat32)

// 语音质量
streamPlayer.configureAudioFormat(sampleRate: 16000, 
                                 channels: 1, 
                                 format: .pcmFormatInt16)

// 高保真质量
streamPlayer.configureAudioFormat(sampleRate: 48000, 
                                 channels: 2, 
                                 format: .pcmFormatFloat32)

// 低延迟配置
streamPlayer.configureAudioFormat(sampleRate: 22050, 
                                 channels: 1, 
                                 format: .pcmFormatInt16)
```

### 4.2 播放控制

```swift
// 播放控制
streamPlayer.resume(isSystemControls: false)  // 开始/恢复播放
streamPlayer.pause(isSystemControls: false)   // 暂停播放
streamPlayer.stop()                           // 停止播放

// 音量控制
streamPlayer.volume = 0.5  // 设置音量 (0.0 - 1.0)

// 播放速度
streamPlayer.playSpeed = 1.5  // 1.5倍速播放
```

## 5. 事件处理

### 5.1 播放事件

```swift
streamPlayer.playEventsBlock = { event in
    switch event {
    case .Playing(let time):
        print("播放中: \(time)秒")
        // 更新UI播放进度
        updatePlaybackProgress(time)
        
    case .Pause:
        print("播放暂停")
        // 更新UI状态
        
    case .Ended:
        print("播放结束")
        // 清理资源
        
    case .Waiting:
        print("等待音频数据")
        // 显示缓冲状态
        
    case .Error(let error):
        print("播放错误: \(error.localizedDescription)")
        // 显示错误信息
        
    case .LogError(let message):
        print("日志: \(message)")
        // 记录日志
        
    default:
        break
    }
}
```

### 5.2 缓冲区监控

```swift
// 定期检查缓冲区状态
Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
    let status = streamPlayer.bufferStatus
    
    if status.queued < 3 && status.isPlaying {
        // 缓冲区不足，需要更多数据
        requestMoreAudioData()
    }
    
    if status.queued > 20 {
        // 缓冲区过多，可能需要清理
        streamPlayer.clearBuffer()
    }
}
```

## 6. 最佳实践

### 6.1 内存管理

```swift
class AudioStreamViewController: UIViewController {
    private var streamPlayer: GXAudioStreamProtocol?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupAudioStream()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cleanupAudioStream()
    }
    
    private func setupAudioStream() {
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        // ... 配置播放器
    }
    
    private func cleanupAudioStream() {
        streamPlayer?.stop()
        streamPlayer = nil
    }
    
    deinit {
        cleanupAudioStream()
    }
}
```

### 6.2 错误处理

```swift
func handleAudioStreamError(_ error: Error) {
    // 根据错误类型采取不同措施
    if let nsError = error as NSError? {
        switch nsError.code {
        case -1001: // 网络超时
            retryConnection()
            
        case -1003: // 主机找不到
            showHostNotFoundAlert()
            
        case -1009: // 无网络连接
            showNoNetworkAlert()
            
        case -1017: // 音频格式不支持
            showFormatNotSupportedAlert()
            
        default:
            showGenericErrorAlert(error)
        }
    }
}
```

### 6.3 性能优化

```swift
// 1. 使用合适的缓冲区大小
let optimalBufferSize = GXAudioStreamUtils.calculateBufferSize(
    duration: 0.5,  // 0.5秒缓冲区
    sampleRate: 44100,
    channels: 2,
    format: .pcmFormatFloat32
)

// 2. 批量处理音频数据
func processAudioDataBatch(_ dataArray: [Data]) {
    for data in dataArray {
        streamPlayer.appendAudioData(data)
    }
}

// 3. 后台播放配置
func setupBackgroundAudio() {
    do {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playback, 
                                    mode: .default, 
                                    options: [.allowBluetooth, 
                                             .allowAirPlay,
                                             .mixWithOthers])
        try audioSession.setActive(true)
    } catch {
        print("音频会话配置失败: \(error)")
    }
}
```

## 7. 调试和测试

### 7.1 调试日志

```swift
// 启用详细日志
streamPlayer.playEventsBlock = { event in
    print("[AudioStream] \(Date()): \(event)")
}

// 添加自定义日志点
func logAudioStreamEvent(_ message: String) {
    print("[AudioStream] \(Date()): \(message)")
    
    // 也可以记录到文件
    recordToLogFile(message)
}
```

### 7.2 单元测试

```swift
import XCTest
@testable import YourApp
import GXAudioPlay

class AudioStreamTests: XCTestCase {
    
    func testAudioStreamPlayback() {
        let streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 44100, 
                                         channels: 2, 
                                         format: .pcmFormatFloat32)
        
        // 创建测试数据
        let testData = createTestAudioData()
        
        // 追加数据
        streamPlayer.appendAudioData(testData)
        
        // 验证缓冲区状态
        let status = streamPlayer.bufferStatus
        XCTAssertGreaterThan(status.queued, 0)
        
        // 清理
        streamPlayer.stop()
    }
    
    private func createTestAudioData() -> Data {
        // 创建测试音频数据
        return Data()
    }
}
```

### 7.3 性能测试

```swift
func testAudioStreamPerformance() {
    let streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
    
    measure {
        // 测试大量数据追加性能
        for _ in 0..<1000 {
            let testData = createRandomAudioData()
            streamPlayer.appendAudioData(testData)
        }
        
        streamPlayer.clearBuffer()
    }
}
```

## 8. 常见问题

### Q1: 没有声音输出
- 检查音频格式配置是否正确
- 确认 AVAudioSession 已正确配置
- 检查设备音量是否静音
- 验证音频数据格式是否匹配配置

### Q2: 播放卡顿
- 监控缓冲区状态，确保数据供应充足
- 调整缓冲区大小
- 检查网络连接质量（对于网络流）
- 降低音频质量设置

### Q3: 内存使用过高
- 定期清理缓冲区
- 使用合适的数据块大小
- 监控内存使用情况
- 及时释放不再使用的播放器

### Q4: 后台播放失败
- 配置正确的 AVAudioSession 类别
- 启用后台音频模式
- 处理音频会话中断
- 测试后台播放场景

## 9. 支持

如有问题，请参考：
- [README.md](README.md)
- [README-STREAM.md](README-STREAM.md)
- GitHub Issues: [https://github.com/gaoguangxiao/GXAudioPlay/issues](https://github.com/gaoguangxiao/GXAudioPlay/issues)
- 邮箱: gaoguangxiao125@sina.com