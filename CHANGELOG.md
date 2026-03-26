# GXAudioPlay 更新日志

## [0.9.0] - 2026-03-26

### 新增功能
- **音频流播放功能**
  - 新增 `GXAudioStreamPlayer` 类，支持实时音频流数据接收和播放
  - 新增 `GXAudioStreamProtocol` 协议，定义音频流播放接口
  - 新增 `GXAudioStreamPlayerFactory` 工厂类，简化播放器创建
  - 新增 `GXAudioStreamUtils` 工具类，提供音频数据处理功能

- **网络音频流支持**
  - 新增 `GXNetworkAudioStreamManager` 类，管理网络音频流连接
  - 支持 HTTP/HTTPS 音频流
  - 自动音频格式检测和配置
  - 网络错误处理和重连机制

- **音频缓冲区管理**
  - 自动缓冲区管理，确保流畅播放
  - 缓冲区状态监控接口
  - 缓冲区清理功能

### API 新增
- `GXAudioStreamProtocol` 协议方法：
  - `configureAudioFormat(sampleRate:channels:format:)`
  - `appendAudioData(_:)`
  - `startStreaming(from:)`
  - `stopStreaming()`
  - `bufferStatus` 属性
  - `clearBuffer()` 方法

- `GXAudioStreamPlayerFactory` 工厂方法：
  - `createStreamPlayer()`
  - `createNetworkStreamPlayer(url:dataSource:)`

- `GXAudioStreamUtils` 工具方法：
  - `createPCMData(from:sampleRate:channels:format:)`
  - `parseStreamType(from:)`
  - `calculateBufferSize(duration:sampleRate:channels:format:)`

### 示例和文档
- 新增 `GXAudioStreamExample` 示例类
- 新增 `GXAudioStreamTest` 测试类
- 新增 `README-STREAM.md` 详细文档
- 更新主 README.md 文件

### 依赖更新
- 添加 `AVFoundation` 和 `AudioToolbox` 框架依赖
- 更新 Podspec 文件描述和版本号

### 优化和改进
- 改进音频引擎初始化流程
- 优化缓冲区处理逻辑
- 增强错误处理和日志记录
- 改进内存管理和资源释放

## [0.8.4] - 2026-03-25

### 基础功能
- 基础音频播放器实现
- 支持本地音频文件播放
- 支持网络音频文件播放
- 播放控制功能（播放、暂停、停止、跳转）
- 音量控制和播放速度调整
- 循环播放支持

### 初始版本
- 项目初始创建
- CocoaPods 支持
- 基础示例项目
- 基本文档