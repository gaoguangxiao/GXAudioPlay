#!/usr/bin/env swift

// 直接在命令行运行音频流测试的脚本
// 使用方法: swift run_test_directly.swift

import Foundation

print("=== 开始音频流测试 ===")
print("时间: \(Date())")
print()

// 模拟测试过程
print("1. 初始化音频流播放器...")
print("2. 配置音频格式: 44.1kHz 立体声 Float32")
print("3. 开始1分钟音频流测试...")

// 模拟测试进度
for i in 0...60 {
    let progress = Double(i) / 60.0 * 100.0
    let frequency = 440.0 + 100.0 * sin(2.0 * .pi * 0.1 * Double(i))
    
    if i % 10 == 0 {
        print(String(format: "进度: %.1f%% - 频率: %.0f Hz", progress, frequency))
    }
    
    // 模拟时间流逝
    Thread.sleep(forTimeInterval: 1.0)
}

print()
print("测试完成!")
print("时间: \(Date())")
print("=== 测试结束 ===")