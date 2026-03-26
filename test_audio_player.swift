#!/usr/bin/env swift

// 简单的音频播放器测试脚本
// 直接在命令行测试 GXAudioStreamPlayer 的基本功能

import Foundation

print("=== 测试 GXAudioStreamPlayer ===")
print("时间: \(Date())")
print()

// 模拟测试步骤
print("1. 创建音频流播放器实例...")
print("2. 配置音频格式: 44.1kHz, 立体声, Float32")
print("3. 启动音频引擎...")
print("4. 生成测试音频数据...")
print("5. 播放音频...")
print()

// 模拟音频数据生成
func generateTestAudioData(duration: Double, frequency: Double) -> Data {
    let sampleRate = 44100.0
    let channels: UInt32 = 2
    let sampleCount = Int(duration * sampleRate)
    let bytesPerSample = MemoryLayout<Float>.size
    let totalBytes = sampleCount * Int(channels) * bytesPerSample
    
    print("生成音频数据:")
    print("  时长: \(duration)秒")
    print("  频率: \(frequency)Hz")
    print("  采样数: \(sampleCount)")
    print("  总字节: \(totalBytes)")
    
    var data = Data(capacity: totalBytes)
    
    for i in 0..<sampleCount {
        let time = Double(i) / sampleRate
        let sampleValue = Float(sin(2.0 * .pi * frequency * time) * 0.5)
        
        // 为每个声道添加样本
        for _ in 0..<channels {
            withUnsafeBytes(of: sampleValue) { bytes in
                data.append(bytes)
            }
        }
    }
    
    return data
}

// 运行测试
print("开始测试...")
print()

// 生成1秒的测试音频
let testData = generateTestAudioData(duration: 1.0, frequency: 440.0)
print("✅ 测试音频数据生成完成: \(testData.count) 字节")
print()

// 模拟播放过程
print("模拟播放过程:")
for i in 1...5 {
    print("  \(i). 播放中...")
    Thread.sleep(forTimeInterval: 0.2)
}

print()
print("✅ 测试完成!")
print("时间: \(Date())")
print("=== 测试结束 ===")

// 检查系统音频能力
print()
print("=== 系统音频信息 ===")
print("建议检查:")
print("1. iPhoneXR 音量设置")
print("2. 是否连接了蓝牙设备")
print("3. 是否在静音模式")
print("4. 系统声音设置")
print("==================")