//
//  GXAudioStreamTest.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation

/// 音频流播放测试类
@objc public class GXAudioStreamTest: NSObject {
    
    
    var streamPlayer: GXAudioStreamPlayer?
    
    /// 测试音频流播放功能
    @objc public func testAudioStreamPlayback() {
        print("=== 开始音频流播放测试 ===")
        
        // 创建流播放器
        streamPlayer = GXAudioStreamPlayer()
        
        guard let lstreamPlayer = streamPlayer else { return  }
        // 配置音频格式
        lstreamPlayer.configureAudioFormat(sampleRate: 44100,
                                         channels: 2,
                                         format: .pcmFormatFloat32)
        
        // 设置播放事件回调
        lstreamPlayer.playEventsBlock = { [weak self] event in
            self?.handleTestEvent(event)
        }
        
        // 模拟接收音频数据
        simulateAudioDataReception(for: lstreamPlayer)
        
        print("=== 音频流播放测试完成 ===")
    }
    
    /// 测试1分钟音频流播放
    @objc public func testOneMinuteAudioStream() {
        print("=== 开始1分钟音频流播放测试 ===")
        print("此测试将生成并播放1分钟的测试音频流")
        
        // 创建流播放器
        streamPlayer = GXAudioStreamPlayer()
        
        guard let lstreamPlayer = streamPlayer else { return  }
        
        // 配置音频格式
        lstreamPlayer.configureAudioFormat(sampleRate: 44100,
                                         channels: 2,
                                         format: .pcmFormatFloat32)
        
        // 设置播放事件回调
        lstreamPlayer.playEventsBlock = { event in
            self.handleTestEvent(event)
        }
        
        // 开始1分钟音频流测试
        simulateOneMinuteAudioStream(for: lstreamPlayer)
        
        print("=== 1分钟音频流播放测试启动 ===")
    }
    
    /// 测试网络音频流功能
    @objc public func testNetworkAudioStream() {
        print("=== 开始网络音频流测试 ===")
        
        // 创建示例播放器
        let example = GXAudioStreamExample()
        
        // 模拟网络流URL（这里使用测试URL）
        if let testURL = URL(string: "https://example.com/test-audio") {
            example.startAudioStream(from: testURL)
            
            // 模拟接收一些音频数据
            example.simulateAudioDataReception()
            
            // 等待一段时间后停止
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                example.stopPlayback()
                print("网络音频流测试完成")
            }
        }
        
        print("=== 网络音频流测试启动 ===")
    }
    
    /// 测试音频缓冲区功能
    @objc public func testAudioBuffer() {
        print("=== 开始音频缓冲区测试 ===")
        
        let streamPlayer = GXAudioStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 44100, 
                                         channels: 2, 
                                         format: .pcmFormatFloat32)
        
        // 创建测试音频数据
        let testData = createTestAudioData()
        
        // 追加数据到缓冲区
        streamPlayer.appendAudioData(testData)
        
        // 检查缓冲区状态
        let status = streamPlayer.bufferStatus
        print("缓冲区状态 - 排队中: \(status.queued), 正在播放: \(status.isPlaying)")
        
        // 清空缓冲区
        streamPlayer.clearBuffer()
        
        print("=== 音频缓冲区测试完成 ===")
    }
    
    /// 测试音频工具函数
    @objc public func testAudioUtils() {
        print("=== 开始音频工具测试 ===")
        
        // 测试流类型解析
        let url1 = "https://example.com/audio.m3u8"
        let url2 = "rtsp://example.com/live"
        let url3 = "https://example.com/audio.mp3"
        
        print("URL1 流类型: \(GXAudioStreamUtils.parseStreamType(from: url1))")
        print("URL2 流类型: \(GXAudioStreamUtils.parseStreamType(from: url2))")
        print("URL3 流类型: \(GXAudioStreamUtils.parseStreamType(from: url3))")
        
        // 测试缓冲区大小计算
        let bufferSize = GXAudioStreamUtils.calculateBufferSize(duration: 1.0,
                                                               sampleRate: 44100,
                                                               channels: 2,
                                                               format: .pcmFormatFloat32)
        print("1秒音频缓冲区大小: \(bufferSize) 字节")
        
        print("=== 音频工具测试完成 ===")
    }
    
    // MARK: - Private Methods
    
    private func handleTestEvent(_ event: PTAudioPlayerEvent) {
        switch event {
        case .Playing(let time):
            print("[测试] 播放中: \(time)秒")
        case .Pause:
            print("[测试] 暂停")
        case .Ended:
            print("[测试] 播放结束")
        case .Waiting:
            print("[测试] 等待音频数据")
        case .Error(let error):
            print("[测试] 错误: \(error.localizedDescription)")
        case .LogError(let message):
            print("[测试] 日志: \(message)")
        default:
            break
        }
    }
    
    private func simulateAudioDataReception(for player: GXAudioStreamPlayer) {
        // 创建模拟音频数据（0.5秒的音频）
        let sampleRate = 44100.0
        let channels: UInt32 = 2
        let duration = 0.5 // 0.5秒
        let sampleCount = Int(duration * sampleRate)
        
        // 创建正弦波音频数据
        var samples = [Float](repeating: 0.0, count: sampleCount)
        let frequency = 440.0 // A4音
        
        for i in 0..<sampleCount {
            let time = Double(i) / sampleRate
            samples[i] = Float(sin(2.0 * .pi * frequency * time) * 0.3)
        }
        
        // 转换为PCM数据
        if let pcmData = GXAudioStreamUtils.createPCMData(from: samples,
                                                         sampleRate: sampleRate,
                                                         channels: channels) {
            print("创建测试音频数据: \(pcmData.count) 字节")
            
            // 追加数据到播放器
            player.appendAudioData(pcmData)
            
            // 等待播放
//            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//                player.stop()
//                print("测试播放完成")
//            }
        } else {
            print("创建测试音频数据失败")
        }
    }
    
    private func simulateOneMinuteAudioStream(for player: GXAudioStreamPlayer) {
        let sampleRate = 44100.0
        let channels: UInt32 = 2
        let totalDuration = 60.0 // 60秒 = 1分钟
        let chunkDuration = 0.5  // 每次发送0.5秒数据
        let chunks = Int(totalDuration / chunkDuration)
        
        print("开始生成1分钟音频流...")
        print("总时长: \(totalDuration)秒")
        print("数据块大小: \(chunkDuration)秒")
        print("总数据块数: \(chunks)个")
        
        // 开始播放
        player.resume(isSystemControls: false)
        
        // 创建定时器，每0.5秒发送一次数据
        var chunkIndex = 0
        let timer = Timer.scheduledTimer(withTimeInterval: chunkDuration, repeats: true) { timer in
            guard chunkIndex < chunks else {
                timer.invalidate()
                print("1分钟音频流生成完成")
                
                // 等待最后的数据播放完成
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    player.stop()
                    print("1分钟音频流播放测试完成")
                }
                return
            }
            
            // 创建当前数据块的音频数据
            let sampleCount = Int(chunkDuration * sampleRate)
            var samples = [Float](repeating: 0.0, count: sampleCount)
            
            // 生成变化的频率，避免单调
            let baseFrequency = 440.0 // A4音
            let currentTime = Double(chunkIndex) * chunkDuration
            let frequency = baseFrequency * (1.0 + 0.2 * sin(2.0 * .pi * 0.5 * currentTime))
            
            for i in 0..<sampleCount {
                let timeInChunk = Double(i) / sampleRate
                let globalTime = currentTime + timeInChunk
                samples[i] = Float(sin(2.0 * .pi * frequency * globalTime) * 0.3)
            }
            
            // 转换为PCM数据
            if let pcmData = GXAudioStreamUtils.createPCMData(from: samples,
                                                             sampleRate: sampleRate,
                                                             channels: channels) {
                player.appendAudioData(pcmData)
                
                // 每10个数据块打印一次进度
                if chunkIndex % 10 == 0 {
                    let progress = Double(chunkIndex) / Double(chunks) * 100.0
                    let currentTime = Double(chunkIndex) * chunkDuration
                    print("进度: \(String(format: "%.1f", progress))% - 已生成 \(String(format: "%.1f", currentTime))秒")
                    
                    // 检查缓冲区状态
                    let status = player.bufferStatus
                    print("缓冲区状态: \(status.queued)个数据块排队")
                }
                
                chunkIndex += 1
            }
        }
        
        // 启动定时器
        RunLoop.current.add(timer, forMode: .common)
        RunLoop.current.run()
    }
    
    private  func createTestAudioData() -> Data {
        // 创建简单的测试音频数据（静音）
        let sampleRate = 44100.0
        let channels: UInt32 = 2
        let duration = 0.1 // 0.1秒
        let sampleCount = Int(duration * sampleRate)
        
        let samples = [Float](repeating: 0.0, count: sampleCount)
        
        if let pcmData = GXAudioStreamUtils.createPCMData(from: samples,
                                                         sampleRate: sampleRate,
                                                         channels: channels) {
            return pcmData
        }
        
        return Data() // 返回空数据
    }
    
    /// 运行所有测试
    @objc public func runAllTests() {
        print("\n🎵 GXAudioPlay 音频流功能测试套件 🎵\n")
        
        testAudioUtils()
        print("\n---\n")
        
        testAudioBuffer()
        print("\n---\n")
        
        testAudioStreamPlayback()
        print("\n---\n")
        
        testNetworkAudioStream()
        
        print("\n✅ 所有测试完成 ✅\n")
    }
    
    /// 运行1分钟音频流测试
    @objc public func runOneMinuteStreamTest() {
        print("\n⏱️ GXAudioPlay 1分钟音频流测试 ⏱️\n")
        print("此测试将生成并播放1分钟的测试音频流")
        print("用于测试长时间音频流播放的稳定性和性能")
        print("========================================\n")
        
        testOneMinuteAudioStream()
        
        print("\n⏱️ 1分钟音频流测试已启动 ⏱️\n")
        print("测试将在后台运行，请等待1分钟...")
    }
    
    // MARK: - PCM文件流式播放测试
    
    /// 测试PCM文件流式播放
    public func testPCMFileStreamPlayback(filePath: String, sampleRate: Double = 44100, channels: UInt32 = 2) {
        print("\n🎵 PCM文件流式播放测试 🎵\n")
        print("文件路径: \(filePath)")
        print("采样率: \(sampleRate) Hz")
        print("声道数: \(channels)")
        print("========================================\n")
        
        guard FileManager.default.fileExists(atPath: filePath) else {
            print("❌ 错误: PCM文件不存在")
            return
        }
        
        do {
            // 读取PCM文件
            let pcmData = try Data(contentsOf: URL(fileURLWithPath: filePath))
            print("✅ PCM文件读取成功")
            print("文件大小: \(pcmData.count) 字节")
            
            // 计算时长
            let bytesPerSample = 2 // 16位 = 2字节
            let bytesPerFrame = bytesPerSample * Int(channels)
            let totalFrames = pcmData.count / bytesPerFrame
            let duration = Double(totalFrames) / sampleRate
            print("音频时长: \(String(format: "%.2f", duration)) 秒 (\(totalFrames) 帧)")
            
            // 创建音频播放器
            streamPlayer = GXAudioStreamPlayer()
//            player.sampleRate = sampleRate
//            player.channels = channels
            guard let lstreamPlayer = streamPlayer else { return  }
            // 配置音频格式
            lstreamPlayer.configureAudioFormat(sampleRate: 44100,
                                             channels: 2,
                                             format: .pcmFormatInt16)
            // 设置播放事件回调
            lstreamPlayer.playEventsBlock = { event in
                switch event {
                case .Playing(let time):
                    print("▶️ 开始播放，时间: \(time)")
                case .TimeUpdate(let time):
                    if Int(time) % 5 == 0 { // 每5秒打印一次进度
                        print("⏱️ 播放进度: \(String(format: "%.1f", time))秒")
                    }
                case .Pause:
                    print("⏸️ 暂停播放")
                case .Ended:
                    print("⏹️ 播放结束")
                case .Error(let error):
                    print("❌ 播放错误: \(error)")
                default:
                    break
                }
            }
            
            // 开始播放
            lstreamPlayer.resume(isSystemControls: false)
            print("✅ 音频播放器已启动")
            
            // 将PCM数据分块发送
            let chunkSize = Int(sampleRate * 0.1) * bytesPerFrame // 每0.1秒的数据
            var offset = 0
            
            print("开始流式播放PCM数据...")
            print("数据块大小: \(chunkSize) 字节 (0.1秒)")
            
            // 创建定时器发送数据
            let timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
                guard offset < pcmData.count else {
                    timer.invalidate()
                    print("✅ PCM数据发送完成")
                    
                    // 等待最后的数据播放完成
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        lstreamPlayer.stop()
                        print("✅ PCM文件流式播放测试完成")
                    }
                    return
                }
                
                // 获取当前数据块
                let endIndex = min(offset + chunkSize, pcmData.count)
                let chunkData = pcmData.subdata(in: offset..<endIndex)
                
                // 发送到播放器
                lstreamPlayer.appendAudioData(chunkData)
                
                // 更新偏移量
                offset = endIndex
                
                // 每发送1秒数据打印一次进度
                let sentSeconds = Double(offset) / Double(bytesPerFrame) / sampleRate
                if Int(sentSeconds) % 2 == 0 && offset > chunkSize {
                    let progress = Double(offset) / Double(pcmData.count) * 100.0
                    print("📤 已发送: \(String(format: "%.1f", progress))% (\(String(format: "%.1f", sentSeconds))秒)")
                }
            }
            
            // 启动定时器
            RunLoop.current.add(timer, forMode: .common)
            RunLoop.current.run()
            
        } catch {
            print("❌ 读取PCM文件失败: \(error)")
        }
    }
    
    /// 运行PCM文件流式播放测试
    @objc public func runPCMFileStreamTest(filePath: String) {
        print("\n🎵 GXAudioPlay PCM文件流式播放测试 🎵\n")
        print("此测试将流式播放指定的PCM文件")
        print("用于测试PCM音频流的播放功能")
        print("========================================\n")
        
        // 默认参数：44.1kHz，立体声
        testPCMFileStreamPlayback(filePath: filePath, sampleRate: 44100, channels: 2)
        
        print("\n🎵 PCM文件流式播放测试已启动 🎵\n")
        print("测试将在后台运行，请等待播放完成...")
    }
}
