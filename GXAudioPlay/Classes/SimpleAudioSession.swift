//
//  SimpleAudioSession.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation

/// 最简单的音频会话配置
/// 完全避免使用可能引起错误的选项
public class SimpleAudioSession {
    
    /// 最简单的音频会话配置方法
    /// 只做最基本的配置，避免所有可能引起错误的选项
    @discardableResult
    public static func configure() -> Bool {
        print("[SimpleAudio] 开始最简单的音频会话配置...")
        
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            // 方法1: 绝对最简单的配置
            print("[SimpleAudio] 尝试方法1: 绝对简单")
            
            // 不设置任何类别，只激活
            try audioSession.setActive(true)
            
            print("[SimpleAudio] ✅ 方法1成功: 仅激活")
            return true
            
        } catch {
            print("[SimpleAudio] ❌ 方法1失败: \(error.localizedDescription)")
        }
        
        // 方法2: 使用默认值
        do {
            print("[SimpleAudio] 尝试方法2: 使用默认值")
            
            // 重置
            try? audioSession.setActive(false)
            Thread.sleep(forTimeInterval: 0.1)
            
            // 使用系统默认类别
            try audioSession.setCategory(AVAudioSession.Category.soloAmbient)
            try audioSession.setActive(true)
            
            print("[SimpleAudio] ✅ 方法2成功: 使用soloAmbient类别")
            return true
            
        } catch {
            print("[SimpleAudio] ❌ 方法2失败: \(error.localizedDescription)")
        }
        
        print("[SimpleAudio] ❌ 最简单的配置也失败了")
        return false
    }
    
    /// 尝试播放音频而不配置音频会话
    /// 让系统自动处理音频会话
    public static func playWithoutConfiguration() {
        print("[SimpleAudio] 尝试不配置音频会话直接播放...")
        print("[SimpleAudio] 让系统自动处理音频路由")
        
        // 什么都不做，让AVAudioPlayer/AVAudioEngine自动处理
        // 这在很多情况下是可行的
    }
    
    /// 检查是否真的需要配置音频会话
    public static func checkIfConfigurationNeeded() -> Bool {
        let audioSession = AVAudioSession.sharedInstance()
        
        print("[SimpleAudio] 检查音频会话状态...")
        print("[SimpleAudio] 当前类别: \(audioSession.category.rawValue)")
        print("[SimpleAudio] 是否激活: \(audioSession.isOtherAudioPlaying ? "其他音频播放中" : "无其他音频")")
        
        // 如果已经有音频在播放，可能不需要配置
        if audioSession.isOtherAudioPlaying {
            print("[SimpleAudio] ⚠️ 其他音频正在播放，建议不配置")
            return false
        }
        
        // 如果已经是播放类别，可能不需要配置
        if audioSession.category == .playback || 
           audioSession.category == .playAndRecord ||
           audioSession.category == .soloAmbient {
            print("[SimpleAudio] ✅ 已经是合适的音频类别，可能不需要配置")
            return false
        }
        
        print("[SimpleAudio] 🔧 可能需要配置音频会话")
        return true
    }
    
    /// 延迟配置音频会话
    /// 在音频开始播放后再尝试配置
    public static func configureAfterDelay(_ delay: TimeInterval = 1.0) {
        print("[SimpleAudio] 计划在 \(delay) 秒后配置音频会话...")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            print("[SimpleAudio] 开始延迟配置...")
            _ = configure()
        }
    }
}