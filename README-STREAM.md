# GXAudioPlay - 音频流播放功能

## 概述

GXAudioPlay 0.9.0 版本新增了音频流播放功能，支持接收和播放实时音频流数据。该功能适用于需要处理实时音频数据的应用场景，如语音通话、音频直播、实时语音识别等。

## 主要特性

1. **实时音频流播放**：支持接收和播放PCM音频流数据
2. **网络音频流**：支持从HTTP/HTTPS URL接收音频流
3. **灵活的音频格式配置**：支持多种采样率、声道数和音频格式
4. **缓冲区管理**：自动管理音频数据缓冲区，确保流畅播放
5. **事件回调**：提供完整的播放状态和错误回调

## 快速开始

### 1. 安装

在 Podfile 中添加：

```ruby
pod 'GXAudioPlay', '~> 0.9.0'
```

### 2. 基本使用

#### 创建音频流播放器

```swift
import GXAudioPlay

// 创建音频流播放器
let streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()

// 配置音频格式（44.1kHz, 立体声, float32）
streamPlayer.configureAudioFormat(sampleRate: 44100, 
                                 channels: 2, 
                                 format: .pcmFormatFloat32)

// 设置播放事件回调
streamPlayer.playEventsBlock = { event in
    switch event {
    case .Playing(let time):
        print("Playing at time: \(time)")
    case .Pause:
        print("Playback paused")
    case .Ended:
        print("Playback ended")
    case .Error(let error):
        print("Playback error: \(error.localizedDescription)")
    default:
        break
    }
}
```

#### 追加音频数据

```swift
// 接收PCM音频数据并播放
let pcmData: Data = ... // 从网络或本地获取的PCM数据
streamPlayer.appendAudioData(pcmData)
```

#### 播放网络音频流

```swift
// 播放网络音频流
if let url = URL(string: "https://example.com/audio-stream") {
    streamPlayer.startStreaming(from: url)
}
```

### 3. 高级功能

#### 网络音频流管理器

```swift
import GXAudioPlay

class AudioStreamViewController: UIViewController {
    private var networkManager: GXNetworkAudioStreamManager?
    private var streamPlayer: GXAudioStreamProtocol?
    
    func startNetworkStream() {
        // 创建流播放器
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        streamPlayer?.configureAudioFormat(sampleRate: 44100, 
                                          channels: 2, 
                                          format: .pcmFormatFloat32)
        
        // 创建网络管理器
        networkManager = GXNetworkAudioStreamManager()
        
        // 开始网络流
        if let url = URL(string: "https://example.com/live-audio") {
            networkManager?.startNetworkStream(from: url, player: streamPlayer!)
        }
    }
    
    func stopNetworkStream() {
        networkManager?.stopNetworkStream()
        streamPlayer?.stop()
    }
}
```

#### 缓冲区状态监控

```swift
// 获取缓冲区状态
let status = streamPlayer.bufferStatus
print("Queued buffers: \(status.queued), Is playing: \(status.isPlaying)")

// 清空缓冲区
streamPlayer.clearBuffer()
```

## API 参考

### GXAudioStreamProtocol

主要协议方法：

- `configureAudioFormat(sampleRate:channels:format:)` - 配置音频格式
- `appendAudioData(_:)` - 追加音频数据到缓冲区
- `startStreaming(from:)` - 开始网络音频流
- `stopStreaming()` - 停止流接收
- `bufferStatus` - 获取缓冲区状态
- `clearBuffer()` - 清空缓冲区

### GXAudioStreamPlayerFactory

工厂方法：

- `createStreamPlayer()` - 创建音频流播放器
- `createNetworkStreamPlayer(url:dataSource:)` - 创建网络音频流播放器

### GXAudioStreamUtils

工具方法：

- `createPCMData(from:sampleRate:channels:format:)` - 创建PCM音频数据
- `parseStreamType(from:)` - 解析音频流类型
- `calculateBufferSize(duration:sampleRate:channels:format:)` - 计算缓冲区大小

## 使用示例

### 示例1：实时语音播放

```swift
class VoiceChatPlayer {
    private let streamPlayer: GXAudioStreamProtocol
    
    init() {
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 16000, 
                                         channels: 1, 
                                         format: .pcmFormatInt16)
    }
    
    func receiveVoiceData(_ data: Data) {
        streamPlayer.appendAudioData(data)
    }
    
    func stopPlayback() {
        streamPlayer.stop()
    }
}
```

### 示例2：音频直播播放器

```swift
class LiveAudioPlayer {
    private var streamPlayer: GXAudioStreamProtocol?
    private var isPlaying = false
    
    func playLiveStream(url: String) {
        guard let streamURL = URL(string: url) else { return }
        
        streamPlayer = GXAudioStreamPlayerFactory.createNetworkStreamPlayer(url: streamURL)
        streamPlayer?.playEventsBlock = { [weak self] event in
            self?.handlePlayEvent(event)
        }
        
        isPlaying = true
    }
    
    private func handlePlayEvent(_ event: PTAudioPlayerEvent) {
        // 处理播放事件
    }
}
```

## 注意事项

1. **音频格式配置**：在追加音频数据前，必须先调用 `configureAudioFormat` 方法
2. **缓冲区管理**：及时监控缓冲区状态，避免缓冲区溢出
3. **网络流**：网络音频流需要处理网络错误和重连逻辑
4. **内存管理**：及时停止播放器和释放资源
5. **音频会话**：确保正确配置AVAudioSession，特别是在后台播放时

## 故障排除

### 常见问题

1. **没有声音**
   - 检查音频格式配置是否正确
   - 确认AVAudioSession已正确配置
   - 检查音量是否设置为0

2. **播放卡顿**
   - 监控缓冲区状态，确保有足够的数据
   - 调整缓冲区大小或数据接收频率
   - 检查网络连接质量（对于网络流）

3. **内存泄漏**
   - 确保在不再使用时调用 `stop()` 方法
   - 检查是否有循环引用

### 调试建议

```swift
// 启用详细日志
streamPlayer.playEventsBlock = { event in
    print("[AudioStream] Event: \(event)")
}

// 定期检查缓冲区状态
Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
    let status = streamPlayer.bufferStatus
    print("[AudioStream] Buffer: \(status.queued), Playing: \(status.isPlaying)")
}
```

## 版本历史

- **0.9.0** (2026-03-26)
  - 新增音频流播放功能
  - 添加GXAudioStreamPlayer类
  - 添加网络音频流支持
  - 添加音频流协议和工具类

## 支持与反馈

如有问题或建议，请通过以下方式联系：
- GitHub Issues: [https://github.com/gaoguangxiao/GXAudioPlay/issues](https://github.com/gaoguangxiao/GXAudioPlay/issues)
- 邮箱: gaoguangxiao125@sina.com