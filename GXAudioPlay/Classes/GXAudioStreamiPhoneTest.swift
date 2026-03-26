//
//  GXAudioStreamiPhoneTest.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation

/// iPhoneXR专用音频流测试类
@objc public class GXAudioStreamiPhoneTest: NSObject {
    
    /// 测试iPhoneXR上的音频流功能
    @objc public static func testOniPhoneXR() {
        print("📱 iPhoneXR音频流功能测试 📱")
        print("设备: iPhoneXR")
        print("时间: \(Date())")
        print("================================\n")
        
        // 测试1：基本音频流功能
        testBasicStreamFunctionality()
        
        // 测试2：1分钟长时间音频流
//        testOneMinuteStream()
//        
//        // 测试3：不同音频格式测试
//        testDifferentAudioFormats()
//        
//        // 测试4：缓冲区压力测试
//        testBufferStress()
        
        print("\n📱 iPhoneXR音频流测试完成 📱")
    }
    
    /// 测试基本音频流功能
    private static func testBasicStreamFunctionality() {
        print("🔧 测试1: 基本音频流功能")
        
        let streamPlayer = GXAudioStreamPlayer()
        
        // iPhoneXR推荐配置：44.1kHz, 立体声
        streamPlayer.configureAudioFormat(sampleRate: 44100, 
                                         channels: 2, 
                                         format: .pcmFormatFloat32)
        
        var testPassed = true
        
        // 测试事件回调
        streamPlayer.playEventsBlock = { event in
            switch event {
            case .Playing:
                print("✅ 播放事件正常")
            case .Pause:
                print("✅ 暂停事件正常")
            case .Ended:
                print("✅ 结束事件正常")
            case .Error(let error):
                print("❌ 错误事件: \(error.localizedDescription)")
                testPassed = false
            default:
                break
            }
        }
        
        // 测试音频数据追加
        let testData = createTestAudioChunk(duration: 0.1, frequency: 440.0)
        streamPlayer.appendAudioData(testData)
        
        // 测试播放控制
        streamPlayer.resume(isSystemControls: false)
        Thread.sleep(forTimeInterval: 0.1)
        streamPlayer.pause(isSystemControls: false)
        Thread.sleep(forTimeInterval: 0.1)
        streamPlayer.resume(isSystemControls: false)
        Thread.sleep(forTimeInterval: 0.2)
        streamPlayer.stop()
        
        // 检查缓冲区状态
        let status = streamPlayer.bufferStatus
        print("缓冲区状态: \(status.queued)个数据块, 播放中: \(status.isPlaying)")
        
        if testPassed {
            print("✅ 基本音频流功能测试通过")
        } else {
            print("❌ 基本音频流功能测试失败")
        }
        print("---\n")
    }
    
    /// 测试1分钟长时间音频流
    private static func testOneMinuteStream() {
        print("⏱️ 测试2: 1分钟长时间音频流")
        print("开始生成1分钟测试音频流...")
        
        let streamPlayer = GXAudioStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 44100, 
                                         channels: 2, 
                                         format: .pcmFormatFloat32)
        
        let startTime = Date()
        var isPlaying = false
        var errorCount = 0
        
        streamPlayer.playEventsBlock = { event in
            switch event {
            case .Playing(let time):
                if !isPlaying {
                    isPlaying = true
                    print("✅ 开始播放: \(String(format: "%.1f", time))秒")
                }
            case .Error(let error):
                errorCount += 1
                print("⚠️ 错误 #\(errorCount): \(error.localizedDescription)")
            case .LogError(let message):
                print("📝 日志: \(message)")
            default:
                break
            }
        }
        
        // 开始播放
        streamPlayer.resume(isSystemControls: false)
        
        // 生成1分钟音频流
        let totalDuration = 60.0 // 60秒
        let chunkDuration = 0.5  // 0.5秒每个数据块
        let chunks = Int(totalDuration / chunkDuration)
        
        print("生成配置:")
        print("  - 总时长: \(totalDuration)秒")
        print("  - 数据块大小: \(chunkDuration)秒")
        print("  - 总数据块数: \(chunks)个")
        print("  - 采样率: 44100 Hz")
        print("  - 声道: 立体声 (2)")
        print("  - 格式: Float32")
        
        for chunkIndex in 0..<chunks {
            let currentTime = Double(chunkIndex) * chunkDuration
            
            // 创建变化的音频数据
            let frequency = 440.0 + 100.0 * sin(2.0 * .pi * 0.1 * currentTime)
            let audioData = createTestAudioChunk(duration: chunkDuration, 
                                                frequency: frequency,
                                                volume: 0.25) // 降低音量避免过载
            
            streamPlayer.appendAudioData(audioData)
            
            // 每10个数据块报告一次进度
            if chunkIndex % 20 == 0 {
                let progress = Double(chunkIndex) / Double(chunks) * 100.0
                let elapsed = Date().timeIntervalSince(startTime)
                let status = streamPlayer.bufferStatus
                
                print("进度: \(String(format: "%5.1f", progress))% | " +
                      "时间: \(String(format: "%5.1f", currentTime))秒 | " +
                      "耗时: \(String(format: "%5.1f", elapsed))秒 | " +
                      "缓冲区: \(status.queued)个")
                
                // 检查缓冲区状态
                if status.queued > 50 {
                    print("⚠️ 缓冲区堆积: \(status.queued)个数据块")
                } else if status.queued < 2 && isPlaying {
                    print("⚠️ 缓冲区不足: \(status.queued)个数据块")
                }
            }
            
            // 稍微延迟，模拟实时数据接收
            Thread.sleep(forTimeInterval: chunkDuration * 0.9)
        }
        
        // 等待最后的数据播放完成
        print("等待最后的数据播放完成...")
        Thread.sleep(forTimeInterval: 5.0)
        
        // 停止播放
        streamPlayer.stop()
        
        let totalElapsed = Date().timeIntervalSince(startTime)
        print("\n1分钟音频流测试完成:")
        print("  - 总耗时: \(String(format: "%.1f", totalElapsed))秒")
        print("  - 错误数: \(errorCount)")
        print("  - 测试状态: \(errorCount == 0 ? "✅ 通过" : "⚠️ 有错误")")
        print("---\n")
    }
    
    /// 测试不同音频格式
    private static func testDifferentAudioFormats() {
        print("🎛️ 测试3: 不同音频格式测试")
        
        let formats: [(sampleRate: Double, channels: UInt32, format: AVAudioCommonFormat, name: String)] = [
            (44100, 2, .pcmFormatFloat32, "CD质量 (44.1kHz, 立体声, Float32)"),
            (48000, 2, .pcmFormatFloat32, "高保真 (48kHz, 立体声, Float32)"),
            (22050, 2, .pcmFormatInt16, "中等质量 (22.05kHz, 立体声, Int16)"),
            (16000, 1, .pcmFormatInt16, "语音质量 (16kHz, 单声道, Int16)"),
            (8000, 1, .pcmFormatInt16, "电话质量 (8kHz, 单声道, Int16)"),
        ]
        
        for (index, format) in formats.enumerated() {
            print("测试格式 \(index + 1)/\(formats.count): \(format.name)")
            
            let streamPlayer = GXAudioStreamPlayer()
            streamPlayer.configureAudioFormat(sampleRate: format.sampleRate,
                                             channels: format.channels,
                                             format: format.format)
            
            // 创建测试数据
            let audioData = createTestAudioChunk(duration: 0.5,
                                                frequency: 440.0,
                                                sampleRate: format.sampleRate,
                                                channels: format.channels,
                                                format: format.format)
            
            streamPlayer.appendAudioData(audioData)
            streamPlayer.resume(isSystemControls: false)
            
            // 播放一小段时间
            Thread.sleep(forTimeInterval: 1.0)
            
            let status = streamPlayer.bufferStatus
            print("  - 缓冲区: \(status.queued)个, 播放中: \(status.isPlaying)")
            
            streamPlayer.stop()
            Thread.sleep(forTimeInterval: 0.5)
            
            print("✅ 格式测试完成\n")
        }
        
        print("---\n")
    }
    
    /// 测试缓冲区压力
    private static func testBufferStress() {
        print("💥 测试4: 缓冲区压力测试")
        print("测试快速发送大量数据时的缓冲区处理能力")
        
        let streamPlayer = GXAudioStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 44100,
                                         channels: 2,
                                         format: .pcmFormatFloat32)
        
        streamPlayer.resume(isSystemControls: false)
        
        let testStart = Date()
        var dataSent = 0
        var maxBufferSize = 0
        
        // 快速发送100个数据块
        for i in 0..<100 {
            let audioData = createTestAudioChunk(duration: 0.1,
                                                frequency: 440.0 + Double(i) * 10.0)
            streamPlayer.appendAudioData(audioData)
            dataSent += audioData.count
            
            let status = streamPlayer.bufferStatus
            maxBufferSize = max(maxBufferSize, status.queued)
            
            if i % 20 == 0 {
                print("已发送 \(i + 1)/100 个数据块, 缓冲区: \(status.queued)个")
            }
            
            // 非常短的延迟，模拟高压力场景
            Thread.sleep(forTimeInterval: 0.01)
        }
        
        // 等待播放完成
        print("等待缓冲区清空...")
        var waitCount = 0
        while streamPlayer.bufferStatus.queued > 0 && waitCount < 50 {
            Thread.sleep(forTimeInterval: 0.1)
            waitCount += 1
            if waitCount % 10 == 0 {
                print("等待中... 缓冲区剩余: \(streamPlayer.bufferStatus.queued)个")
            }
        }
        
        streamPlayer.stop()
        
        let totalTime = Date().timeIntervalSince(testStart)
        let dataRate = Double(dataSent) / totalTime / 1024.0 // KB/s
        
        print("\n缓冲区压力测试结果:")
        print("  - 总数据量: \(dataSent / 1024) KB")
        print("  - 总时间: \(String(format: "%.1f", totalTime))秒")
        print("  - 数据速率: \(String(format: "%.1f", dataRate)) KB/s")
        print("  - 最大缓冲区大小: \(maxBufferSize)个数据块")
        print("  - 最终缓冲区: \(streamPlayer.bufferStatus.queued)个数据块")
        
        if maxBufferSize < 100 {
            print("✅ 缓冲区压力测试通过")
        } else {
            print("⚠️ 缓冲区压力较大，最大达到 \(maxBufferSize)个数据块")
        }
        print("---\n")
    }
    
    // MARK: - 工具方法
    
    private static func createTestAudioChunk(duration: Double,
                                           frequency: Double,
                                           volume: Float = 0.3,
                                           sampleRate: Double = 44100.0,
                                           channels: UInt32 = 2,
                                           format: AVAudioCommonFormat = .pcmFormatFloat32) -> Data {
        let sampleCount = Int(duration * sampleRate)
        var samples = [Float](repeating: 0.0, count: sampleCount)
        
        for i in 0..<sampleCount {
            let time = Double(i) / sampleRate
            samples[i] = Float(sin(2.0 * .pi * frequency * time) * Double(volume))
        }
        
        if let pcmData = GXAudioStreamUtils.createPCMData(from: samples,
                                                         sampleRate: sampleRate,
                                                         channels: channels,
                                                         format: format) {
            return pcmData
        }
        
        return Data()
    }
    
    /// 运行iPhoneXR完整测试套件
    @objc public static func runCompleteiPhoneTest() {
        print("\n" + String(repeating: "=", count: 50))
        print("📱 iPhoneXR音频流完整测试套件 📱")
        print(String(repeating: "=", count: 50) + "\n")
        
        print("测试计划:")
        print("1. 基本音频流功能测试")
        print("2. 1分钟长时间音频流测试")
        print("3. 不同音频格式兼容性测试")
        print("4. 缓冲区压力测试")
        print("\n预计总耗时: 约2分钟")
        print("\n" + String(repeating: "-", count: 50))
        
        // 运行测试
        testOniPhoneXR()
        
        print("\n" + String(repeating: "=", count: 50))
        print("📱 测试完成！建议检查以下内容：")
        print("1. 音频输出是否正常")
        print("2. 是否有卡顿或延迟")
        print("3. 内存使用是否稳定")
        print("4. 电池消耗是否合理")
        print(String(repeating: "=", count: 50) + "\n")
    }
}
