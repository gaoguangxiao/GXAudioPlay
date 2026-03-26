#!/usr/bin/env swift

import Foundation

// 首先，让我创建一个简单的PCM流播放器实现，不依赖外部库
// 如果AudioStreamer不可用，我们可以使用这个实现

class SimplePCMStreamPlayer {
    
    // MARK: - 音频参数
    struct AudioFormat {
        let sampleRate: Double
        let channels: UInt32
        let bitsPerSample: UInt32
        
        var bytesPerFrame: Int {
            return Int(bitsPerSample / 8 * channels)
        }
        
        var bytesPerSecond: Int {
            return Int(Double(bytesPerFrame) * sampleRate)
        }
    }
    
    // MARK: - 播放状态
    enum PlaybackState {
        case stopped
        case playing
        case paused
        case buffering
        case error(String)
    }
    
    // MARK: - 属性
    private let audioFormat: AudioFormat
    private var playbackState: PlaybackState = .stopped
    private var audioBuffer: [Data] = []
    private let bufferQueue = DispatchQueue(label: "com.audiostream.buffer")
    private var isProcessing = false
    
    // MARK: - 回调
    var onStateChanged: ((PlaybackState) -> Void)?
    var onError: ((Error) -> Void)?
    var onProgress: ((Double, Double) -> Void)? // 当前时间, 总时间
    
    // MARK: - 初始化
    init(sampleRate: Double = 44100, channels: UInt32 = 2, bitsPerSample: UInt32 = 16) {
        self.audioFormat = AudioFormat(
            sampleRate: sampleRate,
            channels: channels,
            bitsPerSample: bitsPerSample
        )
        
        print("🎵 SimplePCMStreamPlayer 初始化")
        print("   采样率: \(sampleRate) Hz")
        print("   声道数: \(channels)")
        print("   位深度: \(bitsPerSample) 位")
    }
    
    // MARK: - 公共方法
    
    /// 开始播放
    func play() {
        guard playbackState != .playing else { return }
        
        updateState(.playing)
        startProcessing()
        
        print("▶️ 开始播放")
    }
    
    /// 暂停播放
    func pause() {
        guard playbackState == .playing else { return }
        
        updateState(.paused)
        print("⏸️ 暂停播放")
    }
    
    /// 停止播放
    func stop() {
        updateState(.stopped)
        clearBuffer()
        print("⏹️ 停止播放")
    }
    
    /// 添加PCM音频数据
    func appendAudioData(_ data: Data) {
        bufferQueue.async { [weak self] in
            guard let self = self else { return }
            
            self.audioBuffer.append(data)
            
            let bufferSize = self.audioBuffer.reduce(0) { $0 + $1.count }
            let bufferDuration = Double(bufferSize) / Double(self.audioFormat.bytesPerSecond)
            
            print("📥 添加音频数据: \(data.count) 字节")
            print("   缓冲区大小: \(bufferSize) 字节 (\(String(format: "%.2f", bufferDuration)) 秒)")
            
            // 如果还没开始处理且缓冲区有足够数据，开始处理
            if !self.isProcessing && bufferDuration > 0.1 {
                self.startProcessing()
            }
        }
    }
    
    /// 从文件流式播放
    func streamFromFile(_ filePath: String) {
        print("📁 从文件流式播放: \(filePath)")
        
        guard FileManager.default.fileExists(atPath: filePath) else {
            print("❌ 文件不存在: \(filePath)")
            return
        }
        
        // 在后台线程读取文件
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                let fileHandle = try FileHandle(forReadingFrom: URL(fileURLWithPath: filePath))
                defer { try? fileHandle.close() }
                
                let fileSize = try FileManager.default.attributesOfItem(atPath: filePath)[.size] as? UInt64 ?? 0
                let chunkSize = self.audioFormat.bytesPerSecond // 1秒数据
                
                print("📁 文件大小: \(fileSize) 字节")
                print("📁 分块大小: \(chunkSize) 字节")
                print("📁 预计时长: \(Double(fileSize) / Double(self.audioFormat.bytesPerSecond), format: .number.precision(.fractionLength(2))) 秒")
                
                var offset: UInt64 = 0
                
                // 开始播放
                self.play()
                
                while offset < fileSize && self.playbackState == .playing {
                    try fileHandle.seek(toOffset: offset)
                    let remaining = fileSize - offset
                    let currentChunkSize = min(UInt64(chunkSize), remaining)
                    
                    let chunkData = fileHandle.readData(ofLength: Int(currentChunkSize))
                    
                    if !chunkData.isEmpty {
                        self.appendAudioData(chunkData)
                    }
                    
                    offset += currentChunkSize
                    
                    // 计算进度
                    let progress = Double(offset) / Double(fileSize)
                    let currentTime = Double(offset) / Double(self.audioFormat.bytesPerSecond)
                    let totalTime = Double(fileSize) / Double(self.audioFormat.bytesPerSecond)
                    
                    DispatchQueue.main.async {
                        self.onProgress?(currentTime, totalTime)
                    }
                    
                    // 控制发送速度
                    if currentChunkSize == chunkSize {
                        Thread.sleep(forTimeInterval: 0.9) // 稍微快于实时，避免缓冲区饥饿
                    }
                }
                
                print("✅ 文件播放完成")
                
            } catch {
                print("❌ 文件读取错误: \(error)")
                self.updateState(.error("文件错误: \(error.localizedDescription)"))
                DispatchQueue.main.async {
                    self.onError?(error)
                }
            }
        }
    }
    
    // MARK: - 私有方法
    
    private func updateState(_ newState: PlaybackState) {
        playbackState = newState
        DispatchQueue.main.async {
            self.onStateChanged?(newState)
        }
    }
    
    private func clearBuffer() {
        bufferQueue.async { [weak self] in
            self?.audioBuffer.removeAll()
        }
    }
    
    private func startProcessing() {
        guard !isProcessing else { return }
        
        isProcessing = true
        updateState(.buffering)
        
        print("🔧 开始处理音频数据...")
        
        // 模拟音频处理线程
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            while self.isProcessing && self.playbackState == .playing {
                // 从缓冲区获取数据
                var dataToPlay: Data?
                
                self.bufferQueue.sync {
                    if !self.audioBuffer.isEmpty {
                        dataToPlay = self.audioBuffer.removeFirst()
                    }
                }
                
                if let data = dataToPlay {
                    // 模拟播放时间
                    let playDuration = Double(data.count) / Double(self.audioFormat.bytesPerSecond)
                    
                    print("🎵 播放数据块: \(data.count) 字节 (\(String(format: "%.3f", playDuration)) 秒)")
                    
                    // 模拟播放时间
                    Thread.sleep(forTimeInterval: playDuration)
                    
                } else {
                    // 缓冲区空，等待更多数据
                    print("⏳ 缓冲区空，等待数据...")
                    Thread.sleep(forTimeInterval: 0.1)
                    
                    // 检查是否应该停止
                    if self.playbackState != .playing {
                        break
                    }
                }
            }
            
            self.isProcessing = false
            print("🔧 音频处理停止")
        }
    }
    
    deinit {
        stop()
        print("🎵 SimplePCMStreamPlayer 销毁")
    }
}

// MARK: - 使用示例

func runExample() {
    print("=== PCM流式播放示例 ===")
    print("")
    
    let player = SimplePCMStreamPlayer()
    
    // 设置回调
    player.onStateChanged = { state in
        print("📊 状态变更: \(state)")
    }
    
    player.onProgress = { currentTime, totalTime in
        print("📈 进度: \(String(format: "%.1f", currentTime))/\(String(format: "%.1f", totalTime)) 秒")
    }
    
    player.onError = { error in
        print("❌ 错误: \(error)")
    }
    
    // 生成测试PCM数据
    print("🎵 生成测试音频数据...")
    
    let sampleRate = 44100.0
    let channels: UInt32 = 2
    let bitsPerSample: UInt32 = 16
    let duration = 5.0 // 5秒
    
    let bytesPerSecond = Int(Double(bitsPerSample / 8 * channels) * sampleRate)
    let totalBytes = Int(duration * Double(bytesPerSecond))
    
    var testData = Data(capacity: totalBytes)
    
    // 生成440Hz正弦波
    for i in 0..<Int(duration * sampleRate) {
        let sampleValue = Int16(0.3 * 32767.0 * sin(2.0 * .pi * 440.0 * Double(i) / sampleRate))
        var littleEndianValue = sampleValue.littleEndian
        
        withUnsafeBytes(of: &littleEndianValue) { bytes in
            testData.append(bytes) // 左声道
            testData.append(bytes) // 右声道
        }
    }
    
    print("✅ 测试数据生成: \(testData.count) 字节")
    print("")
    
    // 测试1: 分块流式播放
    print("🧪 测试1: 分块流式播放")
    
    let chunkSize = bytesPerSecond // 1秒数据
    var offset = 0
    
    player.play()
    
    while offset < testData.count {
        let end = min(offset + chunkSize, testData.count)
        let chunk = testData[offset..<end]
        player.appendAudioData(chunk)
        
        offset = end
        
        // 稍微等待，模拟实时数据流
        Thread.sleep(forTimeInterval: 0.8)
    }
    
    // 等待播放完成
    print("⏳ 等待播放完成...")
    Thread.sleep(forTimeInterval: 6.0)
    
    // 清理
    print("\n🧹 清理...")
    player.stop()
    
    print("\n✅ 示例完成")
    print("=== 示例结束 ===")
}

// 运行示例
runExample()