import Foundation
import AVFoundation

/// 测试PCM音频播放
class PCMAudioPlayerTest {
    
    /// 播放PCM文件
    static func playPCMFile(at path: String, sampleRate: Double = 44100, channels: Int = 1) {
        guard let url = URL(string: path) ?? URL(fileURLWithPath: path) else {
            print("❌ 无效的文件路径: \(path)")
            return
        }
        
        do {
            // 读取PCM数据
            let pcmData = try Data(contentsOf: url)
            print("📊 PCM文件信息:")
            print("   文件大小: \(pcmData.count) 字节")
            print("   采样率: \(sampleRate) Hz")
            print("   声道数: \(channels)")
            print("   位深度: 16位")
            
            // 计算时长
            let bytesPerSample = 2 // 16位 = 2字节
            let bytesPerFrame = bytesPerSample * channels
            let totalFrames = pcmData.count / bytesPerFrame
            let duration = Double(totalFrames) / sampleRate
            print("   时长: \(duration) 秒 (\(totalFrames) 帧)")
            
            // 创建音频格式
            let format = AVAudioFormat(commonFormat: .pcmFormatInt16,
                                      sampleRate: sampleRate,
                                      channels: AVAudioChannelCount(channels),
                                      interleaved: true)
            
            guard let audioFormat = format else {
                print("❌ 无法创建音频格式")
                return
            }
            
            // 创建PCM缓冲区
            let frameCapacity = AVAudioFrameCount(totalFrames)
            guard let pcmBuffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCapacity) else {
                print("❌ 无法创建PCM缓冲区")
                return
            }
            
            // 复制数据到缓冲区
            pcmBuffer.frameLength = frameCapacity
            
            // 将Data复制到缓冲区
            pcmData.withUnsafeBytes { rawBufferPointer in
                guard let int16Pointer = rawBufferPointer.bindMemory(to: Int16.self).baseAddress else {
                    print("❌ 无法绑定内存到Int16")
                    return
                }
                
                if channels == 1 {
                    // 单声道
                    for i in 0..<Int(frameCapacity) {
                        pcmBuffer.int16ChannelData![0][i] = int16Pointer[i]
                    }
                } else if channels == 2 {
                    // 立体声 - 假设数据是交错的: LRLRLR...
                    for i in 0..<Int(frameCapacity) {
                        pcmBuffer.int16ChannelData![0][i] = int16Pointer[i * 2]      // 左声道
                        pcmBuffer.int16ChannelData![1][i] = int16Pointer[i * 2 + 1]  // 右声道
                    }
                }
            }
            
            print("✅ PCM缓冲区创建成功: \(frameCapacity) 帧")
            
            // 这里可以添加播放代码
            // 例如使用GXAudioEnginePlayer播放pcmBuffer
            
        } catch {
            print("❌ 读取PCM文件失败: \(error)")
        }
    }
    
    /// 生成测试PCM数据（Swift版本）
    static func generateTestPCM(duration: TimeInterval = 60.0,
                               sampleRate: Double = 44100,
                               frequency: Double = 440.0,
                               amplitude: Float = 0.5) -> Data {
        
        let totalFrames = Int(duration * sampleRate)
        let bytesPerSample = 2 // 16位
        let totalBytes = totalFrames * bytesPerSample
        
        var pcmData = Data(capacity: totalBytes)
        
        for i in 0..<totalFrames {
            // 生成正弦波
            let sample = Int16(amplitude * 32767.0 * Float(sin(2.0 * .pi * frequency * Double(i) / sampleRate)))
            
            // 小端字节序
            let sampleBytes = withUnsafeBytes(of: sample.littleEndian) { Data($0) }
            pcmData.append(sampleBytes)
        }
        
        print("🎵 生成的PCM数据:")
        print("   时长: \(duration) 秒")
        print("   采样率: \(sampleRate) Hz")
        print("   频率: \(frequency) Hz")
        print("   总帧数: \(totalFrames)")
        print("   数据大小: \(pcmData.count) 字节")
        
        return pcmData
    }
}

// 使用示例
print("=== PCM音频播放测试 ===")

// 1. 测试播放已创建的PCM文件
print("\n1. 测试播放1分钟PCM文件:")
PCMAudioPlayerTest.playPCMFile(at: "test_audio_1min.pcm", sampleRate: 44100, channels: 1)

print("\n2. 测试播放立体声PCM文件:")
PCMAudioPlayerTest.playPCMFile(at: "test_audio_stereo.pcm", sampleRate: 44100, channels: 2)

print("\n3. 测试播放48kHz PCM文件:")
PCMAudioPlayerTest.playPCMFile(at: "test_audio_48k.pcm", sampleRate: 48000, channels: 1)

// 4. 生成新的测试PCM数据
print("\n4. 生成10秒测试PCM数据:")
let testPCMData = PCMAudioPlayerTest.generateTestPCM(duration: 10.0)

// 保存到文件
let testFilePath = "generated_test.pcm"
do {
    try testPCMData.write(to: URL(fileURLWithPath: testFilePath))
    print("✅ 测试PCM数据已保存到: \(testFilePath)")
} catch {
    print("❌ 保存测试PCM数据失败: \(error)")
}

print("\n=== 测试完成 ===")