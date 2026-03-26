//
//  GXAudioStreamExample.swift
//  GXAudioPlay
//
//  Created by 高广校 on 2026/3/26.
//

import Foundation
import AVFoundation

/// 音频流播放示例
public class GXAudioStreamExample: NSObject, GXAudioStreamDataSource {
    
    private var streamPlayer: GXAudioStreamProtocol?
    
    /// 开始播放音频流
    /// - Parameter url: 音频流URL
    public func startAudioStream(from url: URL) {
        // 创建流播放器
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        
        // 配置音频格式（44.1kHz, 立体声, float32）
        streamPlayer?.configureAudioFormat(sampleRate: 44100, 
                                          channels: 2, 
                                          format: .pcmFormatFloat32)
        
        // 设置播放事件回调
        streamPlayer?.playEventsBlock = { [weak self] event in
            self?.handlePlayEvent(event)
        }
        
        // 开始流播放
        streamPlayer?.startStreaming(from: url)
        
        print("Started audio stream from: \(url.absoluteString)")
    }
    
    /// 手动追加音频数据
    /// - Parameter audioData: PCM音频数据
    public func appendAudioDataManually(_ audioData: Data) {
        streamPlayer?.appendAudioData(audioData)
        print("Appended audio data: \(audioData.count) bytes")
    }
    
    /// 停止播放
    public func stopPlayback() {
        streamPlayer?.stop()
        print("Playback stopped")
    }
    
    /// 获取缓冲区状态
    public func printBufferStatus() {
        guard let status = streamPlayer?.bufferStatus else { return }
        print("Buffer status - Queued: \(status.queued), IsPlaying: \(status.isPlaying)")
    }
    
    /// 清空缓冲区
    public func clearAudioBuffer() {
        streamPlayer?.clearBuffer()
        print("Audio buffer cleared")
    }
    
    /// 模拟接收音频数据
    public func simulateAudioDataReception() {
        // 创建模拟音频数据（1秒的静音）
        let sampleRate = 44100.0
        let channels: UInt32 = 2
        let duration = 1.0 // 1秒
        let sampleCount = Int(duration * sampleRate)
        
        var samples = [Float](repeating: 0.0, count: sampleCount)
        
        // 添加一些简单的正弦波
        let frequency = 440.0 // A4音
        for i in 0..<sampleCount {
            let time = Double(i) / sampleRate
            samples[i] = Float(sin(2.0 * .pi * frequency * time) * 0.5)
        }
        
        // 转换为PCM数据
        if let pcmData = GXAudioStreamUtils.createPCMData(from: samples,
                                                         sampleRate: sampleRate,
                                                         channels: channels) {
            appendAudioDataManually(pcmData)
        }
    }
    
    // MARK: - GXAudioStreamDataSource
    
    public func audioStreamPlayer(_ streamPlayer: GXAudioPlayerProtocol, 
                                 didReceiveAudioData data: Data, 
                                 isLast: Bool) {
        print("Received audio data: \(data.count) bytes, isLast: \(isLast)")
        
        // 这里可以处理接收到的音频数据
        // 例如：解码、分析、转发等
    }
    
    public func audioStreamPlayer(_ streamPlayer: GXAudioPlayerProtocol, 
                                 didFailWithError error: Error) {
        print("Audio stream error: \(error.localizedDescription)")
    }
    
    public func audioStreamPlayer(_ streamPlayer: GXAudioPlayerProtocol, 
                                 didChangeStatus status: String) {
        print("Audio stream status changed: \(status)")
    }
    
    // MARK: - Private Methods
    
    private func handlePlayEvent(_ event: PTAudioPlayerEvent) {
        switch event {
        case .Playing(let time):
            print("Playing at time: \(time)")
        case .Pause:
            print("Playback paused")
        case .Ended:
            print("Playback ended")
        case .Waiting:
            print("Waiting for audio data")
        case .Error(let error):
            print("Playback error: \(error.localizedDescription)")
        case .LogError(let message):
            print("Log: \(message)")
        default:
            break
        }
    }
}

/// 网络音频流管理器
public class GXNetworkAudioStreamManager: NSObject, URLSessionDataDelegate {
    
    private var urlSession: URLSession?
    private var dataTask: URLSessionDataTask?
    private var audioDataBuffer = Data()
    private var streamPlayer: GXAudioStreamProtocol?
    private var isStreaming = false
    
    /// 开始网络音频流
    /// - Parameters:
    ///   - url: 音频流URL
    ///   - player: 音频流播放器
    public func startNetworkStream(from url: URL, player: GXAudioStreamProtocol) {
        self.streamPlayer = player
        
        // 配置URLSession
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 300
        
        urlSession = URLSession(configuration: configuration, 
                               delegate: self, 
                               delegateQueue: nil)
        
        // 创建数据任务
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("audio/*", forHTTPHeaderField: "Accept")
        
        dataTask = urlSession?.dataTask(with: request)
        dataTask?.resume()
        
        isStreaming = true
        print("Started network stream from: \(url.absoluteString)")
    }
    
    /// 停止网络音频流
    public func stopNetworkStream() {
        dataTask?.cancel()
        urlSession?.invalidateAndCancel()
        isStreaming = false
        audioDataBuffer.removeAll()
        print("Network stream stopped")
    }
    
    // MARK: - URLSessionDataDelegate
    
    public func urlSession(_ session: URLSession, 
                          dataTask: URLSessionDataTask, 
                          didReceive data: Data) {
        guard isStreaming else { return }
        
        // 追加数据到缓冲区
        audioDataBuffer.append(data)
        
        // 处理音频数据（这里需要根据音频格式进行解析）
        // 对于简单的PCM流，可以直接传递给播放器
        // 对于编码的音频（如MP3、AAC），需要先解码
        
        // 示例：假设是原始PCM数据
        streamPlayer?.appendAudioData(data)
        
        print("Received network data: \(data.count) bytes, total buffer: \(audioDataBuffer.count) bytes")
    }
    
    public func urlSession(_ session: URLSession, 
                          task: URLSessionTask, 
                          didCompleteWithError error: Error?) {
        if let error = error {
            print("Network stream completed with error: \(error.localizedDescription)")
            streamPlayer?.playEventsBlock?(.Error(error as NSError))
        } else {
            print("Network stream completed successfully")
        }
        
        isStreaming = false
        audioDataBuffer.removeAll()
    }
    
    public func urlSession(_ session: URLSession, 
                          dataTask: URLSessionDataTask, 
                          didReceive response: URLResponse, 
                          completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        
        guard let httpResponse = response as? HTTPURLResponse else {
            completionHandler(.cancel)
            return
        }
        
        print("Received response: \(httpResponse.statusCode)")
        
        if httpResponse.statusCode == 200 {
            completionHandler(.allow)
            
            // 根据Content-Type配置音频格式
            if let contentType = httpResponse.allHeaderFields["Content-Type"] as? String {
                print("Content-Type: \(contentType)")
                configureAudioFormat(for: contentType)
            }
        } else {
            completionHandler(.cancel)
        }
    }
    
    // MARK: - Private Methods
    
    private func configureAudioFormat(for contentType: String) {
        guard let player = streamPlayer else { return }
        
        // 根据Content-Type配置音频格式
        if contentType.contains("audio/mpeg") || contentType.contains("audio/mp3") {
            // MP3格式，需要解码
            player.configureAudioFormat(sampleRate: 44100, 
                                       channels: 2, 
                                       format: .pcmFormatFloat32)
        } else if contentType.contains("audio/aac") {
            // AAC格式
            player.configureAudioFormat(sampleRate: 44100, 
                                       channels: 2, 
                                       format: .pcmFormatFloat32)
        } else if contentType.contains("audio/wav") {
            // WAV格式
            player.configureAudioFormat(sampleRate: 44100, 
                                       channels: 2, 
                                       format: .pcmFormatFloat32)
        } else {
            // 默认配置
            player.configureAudioFormat(sampleRate: 44100, 
                                       channels: 2, 
                                       format: .pcmFormatFloat32)
        }
    }
}