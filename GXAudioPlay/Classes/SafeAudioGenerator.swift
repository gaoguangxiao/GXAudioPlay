//
//  SafeAudioGenerator.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation

/// 安全的音频数据生成器
/// 避免内存访问错误和崩溃
public class SafeAudioGenerator {
    
    /// 生成安全的PCM音频数据
    /// - Parameters:
    ///   - duration: 音频时长（秒）
    ///   - sampleRate: 采样率
    ///   - channels: 声道数
    ///   - frequency: 频率（Hz）
    /// - Returns: 安全的音频数据
    public static func generateSineWave(duration: Double,
                                       sampleRate: Double = 44100.0,
                                       channels: UInt32 = 2,
                                       frequency: Double = 440.0) -> Data {
        
        print("[SafeAudioGenerator] 生成正弦波音频数据...")
        print("  时长: \(duration)秒")
        print("  采样率: \(sampleRate)Hz")
        print("  声道数: \(channels)")
        print("  频率: \(frequency)Hz")
        
        let sampleCount = Int(duration * sampleRate)
        let bytesPerSample = MemoryLayout<Float>.size
        let totalBytes = sampleCount * Int(channels) * bytesPerSample
        
        print("  总采样数: \(sampleCount)")
        print("  总字节数: \(totalBytes)")
        
        // 预分配内存，避免动态增长
        var data = Data(count: totalBytes)
        
        // 安全地填充数据
        data.withUnsafeMutableBytes { mutableRawBufferPointer in
            guard let baseAddress = mutableRawBufferPointer.baseAddress else {
                print("[SafeAudioGenerator] ❌ 内存分配失败")
                return
            }
            
            let floatPtr = baseAddress.bindMemory(to: Float.self, capacity: sampleCount * Int(channels))
            
            for i in 0..<sampleCount {
                let time = Double(i) / sampleRate
                let sampleValue = Float(sin(2.0 * .pi * frequency * time) * 0.5)
                
                // 为每个声道填充相同的样本值
                for channel in 0..<channels {
                    let index = i * Int(channels) + Int(channel)
                    if index < sampleCount * Int(channels) {
                        floatPtr[index] = sampleValue
                    }
                }
            }
        }
        
        print("[SafeAudioGenerator] ✅ 音频数据生成完成: \(data.count) 字节")
        return data
    }
    
    /// 生成分块的音频数据（避免一次性生成大量数据）
    /// - Parameters:
    ///   - totalDuration: 总时长
    ///   - chunkDuration: 每块时长
    ///   - sampleRate: 采样率
    ///   - channels: 声道数
    ///   - baseFrequency: 基础频率
    /// - Returns: 音频数据块数组
    public static func generateChunkedAudio(totalDuration: Double,
                                           chunkDuration: Double = 0.5,
                                           sampleRate: Double = 44100.0,
                                           channels: UInt32 = 2,
                                           baseFrequency: Double = 440.0) -> [Data] {
        
        print("[SafeAudioGenerator] 生成分块音频数据...")
        print("  总时长: \(totalDuration)秒")
        print("  每块时长: \(chunkDuration)秒")
        
        let totalChunks = Int(totalDuration / chunkDuration)
        var chunks: [Data] = []
        
        for chunkIndex in 0..<totalChunks {
            // 每块使用稍微不同的频率，避免单调
            let frequency = baseFrequency + Double(chunkIndex % 8) * 10.0
            let chunkData = generateSineWave(duration: chunkDuration,
                                            sampleRate: sampleRate,
                                            channels: channels,
                                            frequency: frequency)
            chunks.append(chunkData)
            
            if chunkIndex % 10 == 0 {
                print("  已生成 \(chunkIndex + 1)/\(totalChunks) 块")
            }
        }
        
        print("[SafeAudioGenerator] ✅ 分块音频数据生成完成: \(chunks.count) 块")
        return chunks
    }
    
    /// 验证音频数据格式
    /// - Parameters:
    ///   - data: 音频数据
    ///   - sampleRate: 采样率
    ///   - channels: 声道数
    /// - Returns: 是否有效
    public static func validateAudioData(_ data: Data,
                                        sampleRate: Double = 44100.0,
                                        channels: UInt32 = 2) -> Bool {
        
        let bytesPerSample = MemoryLayout<Float>.size
        let bytesPerFrame = bytesPerSample * Int(channels)
        
        // 检查数据大小是否匹配
        if data.count % bytesPerFrame != 0 {
            print("[SafeAudioGenerator] ❌ 数据大小不匹配: \(data.count) 字节不是 \(bytesPerFrame) 的倍数")
            return false
        }
        
        let frameCount = data.count / bytesPerFrame
        let expectedDuration = Double(frameCount) / sampleRate
        
        print("[SafeAudioGenerator] 音频数据验证:")
        print("  数据大小: \(data.count) 字节")
        print("  每帧字节: \(bytesPerFrame)")
        print("  总帧数: \(frameCount)")
        print("  时长: \(String(format: "%.3f", expectedDuration))秒")
        print("  采样率: \(sampleRate)Hz")
        
        return true
    }
    
    /// 创建安全的AVAudioPCMBuffer
    /// - Parameters:
    ///   - data: PCM音频数据
    ///   - format: 音频格式
    /// - Returns: 安全的音频缓冲区
    public static func createSafeAudioBuffer(from data: Data,
                                            format: AVAudioFormat) -> AVAudioPCMBuffer? {
        
        print("[SafeAudioGenerator] 创建安全的音频缓冲区...")
        
        let bytesPerFrame = format.streamDescription.pointee.mBytesPerFrame
        let frameCount = AVAudioFrameCount(data.count) / bytesPerFrame
        
        print("  输入数据: \(data.count) 字节")
        print("  每帧字节: \(bytesPerFrame)")
        print("  帧数: \(frameCount)")
        
        guard frameCount > 0 else {
            print("[SafeAudioGenerator] ❌ 帧数为0")
            return nil
        }
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            print("[SafeAudioGenerator] ❌ 创建缓冲区失败")
            return nil
        }
        
        buffer.frameLength = frameCount
        
        // 安全地复制数据
        data.withUnsafeBytes { rawBufferPointer in
            guard let sourcePtr = rawBufferPointer.baseAddress else {
                print("[SafeAudioGenerator] ❌ 源数据指针为空")
                return
            }
            
            guard let destPtr = buffer.audioBufferList.pointee.mBuffers.mData else {
                print("[SafeAudioGenerator] ❌ 目标缓冲区指针为空")
                return
            }
            
            let copySize = min(data.count, Int(buffer.audioBufferList.pointee.mBuffers.mDataByteSize))
            memcpy(destPtr, sourcePtr, copySize)
            
            print("[SafeAudioGenerator] ✅ 安全复制完成: \(copySize) 字节")
        }
        
        return buffer
    }
}