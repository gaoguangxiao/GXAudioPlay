//
//  GXAudioStreamPlayer.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation
import RxSwift
import GGXSwiftExtension

/// 音频流播放器，支持接收和播放音频流数据
public class GXAudioStreamPlayer: NSObject, GXAudioStreamProtocol {
    
    // MARK: - GXAudioPlayerProtocol Properties
    
    public var track: String = ""
    
    public var audioPath: String = ""
    
    public var playSpeed: Float = 1.0 {
        didSet {
            timePitch.rate = playSpeed
        }
    }
    
    public var volume: Float = 1.0 {
        didSet {
            volumeEffect.globalGain = volume
        }
    }
    
    public var loop: Bool = false
    
    public var numberOfLoops: Int = 0
    
    public var timeEvent: Bool = false
    
    public var playEventsBlock: ((PTAudioPlayerEvent) -> Void)?
    
    public var status: PTAudioPlayerEvent = .None
    
    public var currentTime: Double {
        if let lastRenderTime = player.lastRenderTime,
           let playerTime = player.playerTime(forNodeTime: lastRenderTime) {
            return Double(playerTime.sampleTime) / Double(format?.sampleRate ?? 44100)
        }
        return 0
    }
    
    public var duration: Double = 0
    
    public var startTime: Date = Date()
    
    public var playbackDuration: Double = 0
    
    public var disposeBag = DisposeBag()
    
    public var isRunning: Bool = false
    
    public var isLaunchOverTimer: Bool = false
    
    public var overTimer: Timer?
    
    public var canPlayResult: Bool = false
    
    public var canPlayCount: Int = 1
    
    public var canPlayResultTime: Double = 1
    
    public var playingEndTime: Double = 0
    
    public var currentPlayCount: Double = 0
    
    // MARK: - Audio Stream Properties
    
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let volumeEffect = AVAudioUnitEQ()
    private let timePitch = AVAudioUnitTimePitch()
    
    private var format: AVAudioFormat?
    private var audioBufferQueue: [AVAudioPCMBuffer] = []
    private var isBufferReady = false
    private var isPlayingFromBuffer = false
    private var bufferQueueLock = NSLock()
    
    private var displayLink: CADisplayLink?
    private var lastBufferTime: Date?
    
    // MARK: - Initialization
    
    public override init() {
        super.init()
        isBufferReady = false
        isPlayingFromBuffer = false
        setupAudioEngine()
        setupAudioSession()
        handleAudioSessionNotification()
    }
    
    deinit {
        stop()
        engine.stop()
    }
    
    // MARK: - Audio Engine Setup
    
    private func setupAudioEngine() {
        // 添加播放节点
        engine.attach(player)
        engine.attach(volumeEffect)
        engine.attach(timePitch)
        
        // 连接节点：player -> volumeEffect -> timePitch -> mainMixerNode
        engine.connect(player, to: volumeEffect, format: nil)
        engine.connect(volumeEffect, to: timePitch, format: nil)
        engine.connect(timePitch, to: engine.mainMixerNode, format: nil)
        
        // 设置默认参数
        volumeEffect.globalGain = volume
        timePitch.rate = playSpeed
        
        // 准备引擎
        engine.prepare()
    }
    
    private func setupAudioSession() {
    do {
        try AVAudioSession.configureAudioSessionForPlayAndRecord()
//        try AudioSessionManager.shared.configureForPlayAndRecord()
        print("Audio session setup successfully")
    } catch {
        print("Failed to setup audio session: \(error)")
        playEventsBlock?(.LogError("Failed to setup audio session: \(error.localizedDescription)"))
    }
}
    
    // MARK: - GXAudioPlayerProtocol Methods
    
    public func play(url: String) throws {
        // 对于流播放器，我们只支持流数据，不支持直接播放URL
        // 如果需要播放URL，请使用其他播放器
        throw NSError(domain: "GXAudioStreamPlayer", code: -1, 
                     userInfo: [NSLocalizedDescriptionKey: "Stream player does not support direct URL playback. Use appendAudioData instead."])
    }
    
    public func replay(url: String) throws {
        // 清空缓冲区并重新开始
        bufferQueueLock.lock()
        audioBufferQueue.removeAll()
        isBufferReady = false
        isPlayingFromBuffer = false
        bufferQueueLock.unlock()
        
        // 停止当前播放
        player.stop()
        engine.stop()
        
        // 重新准备引擎
        engine.prepare()
        
        playEventsBlock?(.LogError("Stream player reinitialized"))
    }
    
    public func pause(isSystemControls: Bool) {
        guard player.isPlaying else { return }
        
        player.pause()
        status = .Pause
        playEventsBlock?(.Pause)
        
        pauseOverTimer()
    }
    
    public func resume(isSystemControls: Bool) {
        guard !player.isPlaying else { return }
        
        // 如果引擎未运行，启动它
        if !engine.isRunning {
            do {
                try engine.start()
            } catch {
                print("Failed to start audio engine: \(error)")
                playEventsBlock?(.Error(error as NSError))
                return
            }
        }
        
        player.play()
        status = .Playing(currentTime)
        playEventsBlock?(.Playing(currentTime))
        
        resumeOverTimer()
    }
    
    public func stop() {
        stop(true)
    }
    
    public func stop(_ issue: Bool) {
        player.stop()
        engine.stop()
        
        bufferQueueLock.lock()
        audioBufferQueue.removeAll()
        isBufferReady = false
        isPlayingFromBuffer = false
        bufferQueueLock.unlock()
        
        status = .Ended
        playEventsBlock?(.Ended)
        
        removeOverTimer()
    }
    
    public func setSeekToTime(seconds: Double) {
        // 流播放器不支持seek，因为数据是实时接收的
        playEventsBlock?(.LogError("Stream player does not support seeking"))
    }
    
    // MARK: - Audio Stream Methods
    
    /// 配置音频格式
    /// - Parameters:
    ///   - sampleRate: 采样率，默认44100
    ///   - channels: 声道数，默认2（立体声）
    ///   - format: 音频格式，默认float
    public func configureAudioFormat(sampleRate: Double = 44100, 
                                    channels: UInt32 = 2,
                                    format: AVAudioCommonFormat = .pcmFormatFloat32) {
        let commonFormat: AVAudioCommonFormat
        switch format {
        case .pcmFormatInt16:
            commonFormat = .pcmFormatInt16
        case .pcmFormatInt32:
            commonFormat = .pcmFormatInt32
        case .pcmFormatFloat32:
            commonFormat = .pcmFormatFloat32
        case .pcmFormatFloat64:
            commonFormat = .pcmFormatFloat64
        @unknown default:
            commonFormat = .pcmFormatFloat32
        }
        
        self.format = AVAudioFormat(commonFormat: commonFormat,
                                   sampleRate: sampleRate,
                                   channels: channels,
                                   interleaved: true)
        
        playEventsBlock?(.LogError("Audio format configured: \(sampleRate)Hz, \(channels) channels"))
    }
    
    /// 追加音频数据到缓冲区
    /// - Parameter audioData: PCM音频数据
    public func appendAudioData(_ audioData: Data) {
        guard let format = format else {
            playEventsBlock?(.LogError("Audio format not configured. Call configureAudioFormat first."))
            return
        }
        
        bufferQueueLock.lock()
        
        // 创建音频缓冲区
        guard let buffer = createPCMBuffer(from: audioData, format: format) else {
            bufferQueueLock.unlock()
            playEventsBlock?(.LogError("Failed to create PCM buffer from audio data"))
            return
        }
        
        audioBufferQueue.append(buffer)
        
        // 如果这是第一个缓冲区，标记为准备就绪
        if !isBufferReady && audioBufferQueue.count > 0 {
            isBufferReady = true
        }
        
        bufferQueueLock.unlock()
        
        // 如果没有在播放，开始播放
        if !isPlayingFromBuffer && isBufferReady {
            startPlayingFromBuffer()
        }
        
        lastBufferTime = Date()
    }
    
    /// 从网络流接收音频数据
    /// - Parameter url: 音频流URL
    public func startStreaming(from url: URL) {
        audioPath = url.absoluteString
        
        // 这里应该实现网络流接收逻辑
        // 由于网络流接收需要更复杂的实现，这里只提供框架
        playEventsBlock?(.LogError("Starting stream from: \(url.absoluteString)"))
        
        // 在实际实现中，这里应该：
        // 1. 创建URLSession数据任务
        // 2. 接收音频数据
        // 3. 调用appendAudioData处理数据
        // 4. 处理网络错误和重连
        
        // 示例：开始播放（实际应该等待数据到达）
        if !engine.isRunning {
            do {
                try engine.start()
                player.play()
                status = .Playing(currentTime)
                playEventsBlock?(.Playing(currentTime))
            } catch {
                playEventsBlock?(.Error(error as NSError))
            }
        }
    }
    
    /// 停止流接收
    public func stopStreaming() {
        stop()
        playEventsBlock?(.LogError("Streaming stopped"))
    }
    
    // MARK: - Private Methods
    
    private func createPCMBuffer(from audioData: Data, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let frameCapacity = UInt32(audioData.count) / (format.streamDescription.pointee.mBytesPerFrame)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCapacity) else {
            return nil
        }
        
        buffer.frameLength = frameCapacity
        
        // 根据格式复制数据
        switch format.commonFormat {
        case .pcmFormatFloat32:
            audioData.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
                if let floatPtr = bytes.bindMemory(to: Float.self).baseAddress {
                    memcpy(buffer.floatChannelData![0], floatPtr, audioData.count)
                }
            }
        case .pcmFormatInt16:
            audioData.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
                if let int16Ptr = bytes.bindMemory(to: Int16.self).baseAddress {
                    memcpy(buffer.int16ChannelData![0], int16Ptr, audioData.count)
                }
            }
        case .pcmFormatInt32:
            audioData.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
                if let int32Ptr = bytes.bindMemory(to: Int32.self).baseAddress {
                    memcpy(buffer.int32ChannelData![0], int32Ptr, audioData.count)
                }
            }
        case .pcmFormatFloat64:
            audioData.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
                if let doublePtr = bytes.bindMemory(to: Double.self).baseAddress {
                    memcpy(buffer.floatChannelData![0], doublePtr, audioData.count)
                }
            }
        @unknown default:
            return nil
        }
        
        return buffer
    }
    
    private func startPlayingFromBuffer() {
        guard !isPlayingFromBuffer else { return }
        
        isPlayingFromBuffer = true
        
        // 启动音频引擎
        if !engine.isRunning {
            do {
                try engine.start()
            } catch {
                playEventsBlock?(.Error(error as NSError))
                isPlayingFromBuffer = false
                return
            }
        }
        
        // 开始播放
        player.play()
        status = .Playing(currentTime)
        playEventsBlock?(.Playing(currentTime))
        
        // 设置定时器检查缓冲区
        scheduleNextBuffer()
    }
    
    private func scheduleBufferCheck() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.checkAndScheduleNextBuffer()
        }
    }
    
    private func checkAndScheduleNextBuffer() {
        guard isPlayingFromBuffer else { return }
        
        bufferQueueLock.lock()
        let hasBuffers = !audioBufferQueue.isEmpty
        bufferQueueLock.unlock()
        
        if hasBuffers {
            scheduleNextBuffer()
        } else {
            // 缓冲区为空，暂停播放等待新数据
            player.pause()
            isPlayingFromBuffer = false
            status = .Waiting
            playEventsBlock?(.Waiting)
            
            // 检查是否超时（10秒无新数据）
            if let lastTime = lastBufferTime, Date().timeIntervalSince(lastTime) > 10 {
                stop()
                playEventsBlock?(.LogError("Stream timeout - no data for 10 seconds"))
            } else {
                // 继续检查
                scheduleBufferCheck()
            }
        }
    }
    
    private func scheduleNextBuffer() {
        bufferQueueLock.lock()
        guard !audioBufferQueue.isEmpty else {
            bufferQueueLock.unlock()
            return
        }
        
        let buffer = audioBufferQueue.removeFirst()
        bufferQueueLock.unlock()
        
        // 安排缓冲区播放
        player.scheduleBuffer(buffer) { [weak self] in
            // 缓冲区播放完成
            DispatchQueue.main.async {
                self?.checkAndScheduleNextBuffer()
            }
        }
        
        // 如果播放器没有在播放，重新开始
        if !player.isPlaying {
            player.play()
        }
    }
    
    // MARK: - Helper Methods
    
    /// 获取缓冲区状态
    public var bufferStatus: (queued: Int, isPlaying: Bool) {
        bufferQueueLock.lock()
        let queued = audioBufferQueue.count
        bufferQueueLock.unlock()
        return (queued, isPlayingFromBuffer)
    }
    
    /// 清空缓冲区
    public func clearBuffer() {
        bufferQueueLock.lock()
        audioBufferQueue.removeAll()
        bufferQueueLock.unlock()
        playEventsBlock?(.LogError("Buffer cleared"))
    }
}
