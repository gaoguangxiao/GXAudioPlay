import AVFoundation

class AudioSessionManager {
    static let shared = AudioSessionManager()
    
    private init() {}
    
    func configureForPlayback(maxRetries: Int = 3) throws {
        var lastError: Error?
        
        for attempt in 1...maxRetries {
            do {
                let audioSession = AVAudioSession.sharedInstance()
                
                // 如果是重试，先停用
                if attempt > 1 {
                    try audioSession.setActive(false)
                    Thread.sleep(forTimeInterval: 0.1) // 短暂延迟
                }
                
                // 配置音频会话
                try audioSession.setCategory(.playback, 
                                           mode: .default, 
                                           options: [.allowBluetooth, .allowAirPlay, .mixWithOthers])
                
                // 激活音频会话
                try audioSession.setActive(true)
                
                print("Audio session configured successfully on attempt \(attempt)")
                return
                
            } catch {
                lastError = error
                print("Audio session configuration attempt \(attempt) failed: \(error)")
                
                if attempt < maxRetries {
                    Thread.sleep(forTimeInterval: 0.2) // 等待后重试
                }
            }
        }
        
        // 所有重试都失败
        if let error = lastError {
            throw error
        }
    }
    
    func configureForPlayAndRecord() throws {
        do {
            try AVAudioSession.configureAudioSessionForPlayAndRecord()
        } catch {
            print("Failed to configure audio session for play and record: \(error)")
            throw error
        }
    }
}
