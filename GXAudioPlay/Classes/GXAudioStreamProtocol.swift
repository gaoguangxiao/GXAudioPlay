//
//  GXAudioStreamProtocol.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation

/// 音频流播放协议扩展
public protocol GXAudioStreamProtocol: GXAudioPlayerProtocol {
    
    // MARK: - Audio Stream Configuration
    
    /// 配置音频格式
    /// - Parameters:
    ///   - sampleRate: 采样率，默认44100
    ///   - channels: 声道数，默认2（立体声）
    ///   - format: 音频格式，默认float
    func configureAudioFormat(sampleRate: Double, 
                             channels: UInt32,
                             format: AVAudioCommonFormat)
    
    /// 追加音频数据到缓冲区
    /// - Parameter audioData: PCM音频数据
    func appendAudioData(_ audioData: Data)
    
    /// 从网络流接收音频数据
    /// - Parameter url: 音频流URL
    func startStreaming(from url: URL)
    
    /// 停止流接收
    func stopStreaming()
    
    /// 获取缓冲区状态
    var bufferStatus: (queued: Int, isPlaying: Bool) { get }
    
    /// 清空缓冲区
    func clearBuffer()
}

/// 音频流数据源协议
public protocol GXAudioStreamDataSource: AnyObject {
    
    /// 音频流数据源
    /// - Parameters:
    ///   - streamPlayer: 流播放器
    ///   - data: 音频数据
    ///   - isLast: 是否是最后一段数据
    func audioStreamPlayer(_ streamPlayer: GXAudioPlayerProtocol, 
                          didReceiveAudioData data: Data, 
                          isLast: Bool)
    
    /// 音频流错误
    /// - Parameters:
    ///   - streamPlayer: 流播放器
    ///   - error: 错误信息
    func audioStreamPlayer(_ streamPlayer: GXAudioPlayerProtocol, 
                          didFailWithError error: Error)
    
    /// 音频流状态变化
    /// - Parameters:
    ///   - streamPlayer: 流播放器
    ///   - status: 状态描述
    func audioStreamPlayer(_ streamPlayer: GXAudioPlayerProtocol, 
                          didChangeStatus status: String)
}

/// 音频流播放器工厂
public class GXAudioStreamPlayerFactory {
    
    /// 创建音频流播放器
    /// - Returns: 音频流播放器实例
    public static func createStreamPlayer() -> GXAudioStreamProtocol {
        return GXAudioStreamPlayer()
    }
    
    /// 创建网络音频流播放器
    /// - Parameters:
    ///   - url: 音频流URL
    ///   - dataSource: 数据源（可选）
    /// - Returns: 音频流播放器实例
    public static func createNetworkStreamPlayer(url: URL, 
                                                dataSource: GXAudioStreamDataSource? = nil) -> GXAudioStreamProtocol {
        let player = GXAudioStreamPlayer()
        
        // 配置默认音频格式（44.1kHz, 立体声, float32）
        player.configureAudioFormat(sampleRate: 44100, 
                                   channels: 2, 
                                   format: .pcmFormatFloat32)
        
        // 开始流播放
        player.startStreaming(from: url)
        
        return player
    }
}

/// 音频流工具类
public class GXAudioStreamUtils {
    
    /// 创建PCM音频数据
    /// - Parameters:
    ///   - samples: 音频样本数组
    ///   - sampleRate: 采样率
    ///   - channels: 声道数
    ///   - format: 音频格式
    /// - Returns: PCM音频数据
    public static func createPCMData(from samples: [Float], 
                                    sampleRate: Double = 44100,
                                    channels: UInt32 = 2,
                                    format: AVAudioCommonFormat = .pcmFormatFloat32) -> Data? {
        
        guard let audioFormat = AVAudioFormat(commonFormat: format,
                                              sampleRate: sampleRate,
                                              channels: channels,
                                              interleaved: true) else { return nil }
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, 
                                           frameCapacity: UInt32(samples.count)) else {
            return nil
        }
        
        buffer.frameLength = UInt32(samples.count)
        
        // 复制样本数据
        for i in 0..<min(samples.count, Int(buffer.frameLength)) {
            buffer.floatChannelData?[0][i] = samples[i]
        }
        
        // 转换为Data
        let frameSize = Int(audioFormat.streamDescription.pointee.mBytesPerFrame)
        let dataSize = Int(buffer.frameLength) * frameSize
        
        return Data(bytes: buffer.floatChannelData![0], 
                   count: dataSize)
    }
    
    /// 解析音频流URL
    /// - Parameter urlString: URL字符串
    /// - Returns: 音频流类型
    public static func parseStreamType(from urlString: String) -> String {
        let url = urlString.lowercased()
        
        if url.hasPrefix("http://") || url.hasPrefix("https://") {
            if url.contains(".m3u8") {
                return "HLS"
            } else if url.contains(".mp3") {
                return "MP3"
            } else if url.contains(".aac") {
                return "AAC"
            } else if url.contains(".wav") {
                return "WAV"
            } else {
                return "HTTP"
            }
        } else if url.hasPrefix("rtsp://") {
            return "RTSP"
        } else if url.hasPrefix("rtmp://") {
            return "RTMP"
        } else if url.hasPrefix("udp://") {
            return "UDP"
        } else {
            return "FILE"
        }
    }
    
    /// 计算音频缓冲区大小
    /// - Parameters:
    ///   - duration: 持续时间（秒）
    ///   - sampleRate: 采样率
    ///   - channels: 声道数
    ///   - format: 音频格式
    /// - Returns: 缓冲区大小（字节）
    public static func calculateBufferSize(duration: Double,
                                          sampleRate: Double = 44100,
                                          channels: UInt32 = 2,
                                          format: AVAudioCommonFormat = .pcmFormatFloat32) -> Int {
        
        let bytesPerSample: Int
        switch format {
        case .pcmFormatInt16:
            bytesPerSample = 2
        case .pcmFormatInt32:
            bytesPerSample = 4
        case .pcmFormatFloat32:
            bytesPerSample = 4
        case .pcmFormatFloat64:
            bytesPerSample = 8
        @unknown default:
            bytesPerSample = 4
        }
        
        let frames = Int(duration * sampleRate)
        return frames * Int(channels) * bytesPerSample
    }
}
