//
//  MP3StreamPlayer.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation

/// MP3音频流播放器
/// 读取MP3文件并转换为PCM数据流式播放
public class MP3StreamPlayer {
    
    private var audioFile: AVAudioFile?
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var audioFormat: AVAudioFormat?
    
    private var isPlaying = false
    private var isPrepared = false
    private var bufferQueue: [AVAudioPCMBuffer] = []
    private let bufferQueueLock = NSLock()
    
    /// 事件回调
    public var playEventsBlock: ((String) -> Void)?
    
    /// 初始化
    public init() {
        print("[MP3StreamPlayer] 初始化")
    }
    
    /// 准备播放MP3文件
    /// - Parameter fileURL: MP3文件URL
    /// - Returns: 是否准备成功
    public func prepare(fileURL: URL) -> Bool {
        print("[MP3StreamPlayer] 准备播放MP3文件: \(fileURL.lastPathComponent)")
        
        do {
            // 检查文件是否存在
            guard FileManager.default.fileExists(atPath: fileURL.path) else {
                print("[MP3StreamPlayer] ❌ 文件不存在: \(fileURL.path)")
                playEventsBlock?("错误: 文件不存在")
                return false
            }
            
            // 创建音频文件
            audioFile = try AVAudioFile(forReading: fileURL)
            guard let audioFile = audioFile else {
                print("[MP3StreamPlayer] ❌ 无法创建音频文件")
                playEventsBlock?("错误: 无法读取音频文件")
                return false
            }
            
            audioFormat = audioFile.processingFormat
            print("[MP3StreamPlayer] ✅ 音频文件加载成功")
            print("[MP3StreamPlayer]   格式: \(audioFormat?.description ?? "未知")")
            print("[MP3StreamPlayer]   时长: \(audioFile.length) 帧")
            print("[MP3StreamPlayer]   采样率: \(audioFile.processingFormat.sampleRate) Hz")
            print("[MP3StreamPlayer]   声道数: \(audioFile.processingFormat.channelCount)")
            
            // 创建音频引擎和播放器节点
            audioEngine = AVAudioEngine()
            playerNode = AVAudioPlayerNode()
            
            guard let audioEngine = audioEngine, let playerNode = playerNode else {
                print("[MP3StreamPlayer] ❌ 无法创建音频引擎")
                playEventsBlock?("错误: 无法创建音频引擎")
                return false
            }
            
            // 连接节点
            audioEngine.attach(playerNode)
            audioEngine.connect(playerNode, to: audioEngine.mainMixerNode, format: audioFormat)
            
            isPrepared = true
            playEventsBlock?("准备完成: \(fileURL.lastPathComponent)")
            return true
            
        } catch {
            print("[MP3StreamPlayer] ❌ 准备失败: \(error.localizedDescription)")
            playEventsBlock?("错误: \(error.localizedDescription)")
            return false
        }
    }
    
    /// 开始播放
    public func start() -> Bool {
        guard isPrepared, let audioEngine = audioEngine, let playerNode = playerNode else {
            print("[MP3StreamPlayer] ❌ 播放器未准备就绪")
            playEventsBlock?("错误: 播放器未准备就绪")
            return false
        }
        
        do {
            // 启动音频引擎
            try audioEngine.start()
            playerNode.play()
            
            isPlaying = true
            print("[MP3StreamPlayer] ✅ 开始播放")
            playEventsBlock?("开始播放")
            
            // 开始读取和播放数据
            startStreaming()
            
            return true
            
        } catch {
            print("[MP3StreamPlayer] ❌ 启动失败: \(error.localizedDescription)")
            playEventsBlock?("错误: \(error.localizedDescription)")
            return false
        }
    }
    
    /// 停止播放
    public func stop() {
        playerNode?.stop()
        audioEngine?.stop()
        isPlaying = false
        isPrepared = false
        
        bufferQueueLock.lock()
        bufferQueue.removeAll()
        bufferQueueLock.unlock()
        
        print("[MP3StreamPlayer] ⏹️ 停止播放")
        playEventsBlock?("停止播放")
    }
    
    /// 暂停播放
    public func pause() {
        playerNode?.pause()
        isPlaying = false
        print("[MP3StreamPlayer] ⏸️ 暂停播放")
        playEventsBlock?("暂停播放")
    }
    
    /// 恢复播放
    public func resume() {
        playerNode?.play()
        isPlaying = true
        print("[MP3StreamPlayer] ▶️ 恢复播放")
        playEventsBlock?("恢复播放")
    }
    
    /// 开始流式读取和播放音频数据
    private func startStreaming() {
        guard let audioFile = audioFile, let playerNode = playerNode else {
            return
        }
        
        // 在后台线程读取和播放
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.readAndPlayAudioData()
        }
    }
    
    /// 读取和播放音频数据
    private func readAndPlayAudioData() {
        guard let audioFile = audioFile, let audioFormat = audioFormat else {
            return
        }
        
        print("[MP3StreamPlayer] 开始读取音频数据...")
        
        let bufferSize: AVAudioFrameCount = 4096  // 每块4096帧
        var totalFramesRead: AVAudioFrameCount = 0
        
        while isPlaying {
            do {
                // 读取音频数据
                let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: bufferSize)!
                try audioFile.read(into: buffer)
                
                if buffer.frameLength == 0 {
                    // 文件读取完成
                    print("[MP3StreamPlayer] 🎵 音频文件读取完成")
                    playEventsBlock?("播放完成")
                    break
                }
                
                totalFramesRead += buffer.frameLength
                
                // 计算进度
                let progress = Float(totalFramesRead) / Float(audioFile.length)
                let progressPercent = Int(progress * 100)
                
                // 更新进度（每10%或最后）
                if progressPercent % 10 == 0 || buffer.frameLength < bufferSize {
                    print("[MP3StreamPlayer] 进度: \(progressPercent)% - 已读取 \(totalFramesRead)/\(audioFile.length) 帧")
                    playEventsBlock?("进度: \(progressPercent)%")
                }
                
                // 调度播放
                playerNode?.scheduleBuffer(buffer) {
                    // 播放完成回调
                    print("[MP3StreamPlayer] 音频块播放完成: \(buffer.frameLength) 帧")
                }
                
                // 如果播放器节点未在播放，启动它
                if playerNode?.isPlaying == false {
                    playerNode?.play()
                }
                
                // 控制读取速度，模拟流式传输
                let bytesPerFrame = audioFormat.streamDescription.pointee.mBytesPerFrame
                let bufferDuration = Double(buffer.frameLength) / audioFormat.sampleRate
                let sleepTime = bufferDuration * 0.9  // 稍微快一点
                
                Thread.sleep(forTimeInterval: sleepTime)
                
            } catch {
                print("[MP3StreamPlayer] ❌ 读取音频数据失败: \(error)")
                playEventsBlock?("错误: 读取失败")
                break
            }
        }
        
        print("[MP3StreamPlayer] 音频数据读取线程结束")
    }
    
    /// 获取音频信息
    public func getAudioInfo() -> [String: Any]? {
        guard let audioFile = audioFile else {
            return nil
        }
        
        return [
            "fileName": audioFile.url.lastPathComponent,
            "duration": Double(audioFile.length) / audioFile.processingFormat.sampleRate,
            "sampleRate": audioFile.processingFormat.sampleRate,
            "channels": audioFile.processingFormat.channelCount,
            "totalFrames": audioFile.length
        ]
    }
    
    /// 获取当前播放状态
    public func getPlaybackStatus() -> [String: Any] {
        return [
            "isPlaying": isPlaying,
            "isPrepared": isPrepared,
            "fileName": audioFile?.url.lastPathComponent ?? "无文件"
        ]
    }
    
    deinit {
        stop()
        print("[MP3StreamPlayer] 释放")
    }
}