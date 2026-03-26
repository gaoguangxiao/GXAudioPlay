//
//  ViewController.swift
//  GXAudioPlay_Example
//
//  Created by gaoguangxiao on 03/26/2026.
//  Copyright (c) 2026 gaoguangxiao. All rights reserved.
//

import UIKit
import GXAudioPlay
import AVFoundation

class ViewController: UIViewController {
    
    // MARK: - Properties
    private var streamPlayer: GXAudioStreamPlayer?
    private var isPlaying = false
    private var currentTime: TimeInterval = 0
    private var totalDuration: TimeInterval = 60.0 // 1分钟
    private var updateTimer: Timer?
    
    // MARK: - UI Components
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "GXAudioPlay 音频流测试"
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textAlignment = .center
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let deviceLabel: UILabel = {
        let label = UILabel()
        label.text = "设备: iPhoneXR"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.textColor = .lightGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "状态: 准备就绪"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .systemGreen
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.text = "00:00 / 01:00"
        label.font = .monospacedDigitSystemFont(ofSize: 28, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let progressView: UIProgressView = {
        let progress = UIProgressView(progressViewStyle: .default)
        progress.progressTintColor = .systemBlue
        progress.trackTintColor = .systemGray
        progress.translatesAutoresizingMaskIntoConstraints = false
        return progress
    }()
    
    private let bufferLabel: UILabel = {
        let label = UILabel()
        label.text = "缓冲区: 0 个数据块"
        label.font = .systemFont(ofSize: 14)
        label.textColor = .lightGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let playButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("▶️ 开始1分钟测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let stopButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("⏹️ 停止", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        button.alpha = 0.5
        return button
    }()
    
    private let logTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.font = .systemFont(ofSize: 12)
        textView.textColor = .lightGray
        textView.backgroundColor = .black.withAlphaComponent(0.7)
        textView.layer.cornerRadius = 8
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    private let volumeSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0
        slider.maximumValue = 1
        slider.value = 0.7
        slider.minimumTrackTintColor = .systemBlue
        slider.maximumTrackTintColor = .systemGray
        slider.translatesAutoresizingMaskIntoConstraints = false
        return slider
    }()
    
    private let volumeLabel: UILabel = {
        let label = UILabel()
        label.text = "音量: 70%"
        label.font = .systemFont(ofSize: 14)
        label.textColor = .lightGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAudioSession()
        initializeStreamPlayer()
        updateDeviceLabel()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cleanup()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // 添加渐变背景
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.systemIndigo.cgColor,
            UIColor.black.cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        // 添加组件
        view.addSubview(titleLabel)
        view.addSubview(deviceLabel)
        view.addSubview(statusLabel)
        view.addSubview(timeLabel)
        view.addSubview(progressView)
        view.addSubview(bufferLabel)
        view.addSubview(playButton)
        view.addSubview(stopButton)
        view.addSubview(volumeSlider)
        view.addSubview(volumeLabel)
        view.addSubview(logTextView)
        
        setupConstraints()
        setupActions()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Title label
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Device label
            deviceLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            deviceLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            deviceLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Status label
            statusLabel.topAnchor.constraint(equalTo: deviceLabel.bottomAnchor, constant: 30),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Time label
            timeLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 30),
            timeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            timeLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Progress view
            progressView.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 10),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // Buffer label
            bufferLabel.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: 10),
            bufferLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bufferLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Play button
            playButton.topAnchor.constraint(equalTo: bufferLabel.bottomAnchor, constant: 30),
            playButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            playButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            playButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Stop button
            stopButton.topAnchor.constraint(equalTo: playButton.bottomAnchor, constant: 20),
            stopButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            stopButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            stopButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Volume slider
            volumeSlider.topAnchor.constraint(equalTo: stopButton.bottomAnchor, constant: 30),
            volumeSlider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            volumeSlider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // Volume label
            volumeLabel.topAnchor.constraint(equalTo: volumeSlider.bottomAnchor, constant: 10),
            volumeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            volumeLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Log text view
            logTextView.topAnchor.constraint(equalTo: volumeLabel.bottomAnchor, constant: 20),
            logTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            logTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            logTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            logTextView.heightAnchor.constraint(equalToConstant: 150)
        ])
    }
    
    private func setupActions() {
        playButton.addTarget(self, action: #selector(playTapped), for: .touchUpInside)
        stopButton.addTarget(self, action: #selector(stopTapped), for: .touchUpInside)
        volumeSlider.addTarget(self, action: #selector(volumeChanged), for: .valueChanged)
    }
    
    private func setupAudioSession() {
    do {
        // 使用统一的音频会话配置
        try AVAudioSession.configureAudioSessionForPlayback()
        addLog("音频会话配置成功")
    } catch {
        addLog("音频会话配置失败: \(error.localizedDescription)")
    }
}
    
    private func initializeStreamPlayer() {
        streamPlayer = GXAudioStreamPlayer()
        streamPlayer?.configureAudioFormat(sampleRate: 44100, 
                                          channels: 2, 
                                          format: .pcmFormatFloat32)
        
        streamPlayer?.playEventsBlock = { [weak self] event in
            DispatchQueue.main.async {
                self?.handlePlayEvent(event)
            }
        }
        
        streamPlayer?.volume = Float(volumeSlider.value)
        
        addLog("音频流播放器初始化完成")
        addLog("格式: 44.1kHz 立体声 Float32")
        addLog("准备开始1分钟测试...")
    }
    
    // MARK: - Actions
    
    @objc private func playTapped() {
        guard let player = streamPlayer else { return }
        
        addLog("开始1分钟音频流测试...")
        addLog("将生成并播放60秒测试音频")
        
        isPlaying = true
        currentTime = 0
        totalDuration = 60.0
        
        // 启用/禁用按钮
        playButton.isEnabled = false
        playButton.alpha = 0.5
        stopButton.isEnabled = true
        stopButton.alpha = 1.0
        
        // 开始播放
        player.resume(isSystemControls: false)
        
        // 开始生成音频数据
        startAudioGeneration()
        
        // 开始更新定时器
        startUpdateTimer()
        
        statusLabel.text = "状态: 播放中"
        statusLabel.textColor = .systemGreen
    }
    
    @objc private func stopTapped() {
        cleanup()
        
        addLog("停止播放")
        statusLabel.text = "状态: 已停止"
        statusLabel.textColor = .systemRed
        
        // 重置UI
        resetUI()
    }
    
    @objc private func volumeChanged() {
        let volume = volumeSlider.value
        streamPlayer?.volume = volume
        volumeLabel.text = String(format: "音量: %.0f%%", volume * 100)
        addLog("音量调整到: \(Int(volume * 100))%")
    }
    
    // MARK: - Audio Generation
    
    private func startAudioGeneration() {
        // 在后台线程生成音频数据，避免阻塞UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self, let player = self.streamPlayer else { return }
            
            let chunkDuration = 0.5 // 0.5秒每个数据块
            let chunks = Int(self.totalDuration / chunkDuration)
            
            self.addLog("开始生成音频数据...")
            self.addLog("数据块大小: \(chunkDuration)秒")
            self.addLog("总数据块数: \(chunks)个")
            
            for chunkIndex in 0..<chunks {
                guard self.isPlaying else { break }
                
                let currentTime = Double(chunkIndex) * chunkDuration
                
                // 生成变化的频率
                let frequency = 440.0 + 100.0 * sin(2.0 * .pi * 0.1 * currentTime)
                
                // 创建音频数据
                let audioData = self.createAudioChunk(duration: chunkDuration, frequency: frequency)
                
                // 追加到播放器
                player.appendAudioData(audioData)
                
                // 每10个数据块更新一次日志
                if chunkIndex % 10 == 0 {
                    let progress = Double(chunkIndex) / Double(chunks) * 100.0
                    DispatchQueue.main.async {
                        self.addLog("生成进度: \(String(format: "%.1f", progress))% - 频率: \(Int(frequency))Hz")
                    }
                }
                
                // 等待一段时间，模拟实时数据流
                Thread.sleep(forTimeInterval: chunkDuration * 0.9)
            }
            
            if self.isPlaying {
                DispatchQueue.main.async {
                    self.addLog("音频数据生成完成")
                }
            }
        }
    }
    
    private func createAudioChunk(duration: Double, frequency: Double) -> Data {
    let sampleRate = 44100.0
    let channels: UInt32 = 2
    let sampleCount = Int(duration * sampleRate)
    
    // 创建PCM数据
    let byteCount = sampleCount * Int(channels) * MemoryLayout<Float>.size
    var data = Data(capacity: byteCount)
    for i in 0..<sampleCount {
        let time = Double(i) / sampleRate
        let sampleValue = Float(sin(2.0 * .pi * frequency * time) * 0.25) // 降低音量避免过载
        
        // 为每个声道添加相同的样本
        for _ in 0..<channels {
            withUnsafeBytes(of: sampleValue) { bytes in
                data.append(contentsOf: bytes)
            }
        }
    }
    
    return data
}
    
    // MARK: - Timer
    
    private func startUpdateTimer() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateUI()
        }
    }
    
    private func updateUI() {
        guard let player = streamPlayer else { return }
        
        // 更新当前时间
        currentTime = min(currentTime + 0.1, totalDuration)
        
        // 更新时间显示
        let currentMinutes = Int(currentTime) / 60
        let currentSeconds = Int(currentTime) % 60
        let totalMinutes = Int(totalDuration) / 60
        let totalSeconds = Int(totalDuration) % 60
        
        timeLabel.text = String(format: "%02d:%02d / %02d:%02d", 
                               currentMinutes, currentSeconds,
                               totalMinutes, totalSeconds)
        
        // 更新进度条
        progressView.progress = Float(currentTime / totalDuration)
        
        // 更新缓冲区状态（简化版本）
        // 在实际实现中，这里应该从播放器获取缓冲区状态
        bufferLabel.text = "缓冲区: 正常"
        bufferLabel.textColor = .lightGray
        
        // 检查是否播放完成
        if currentTime >= totalDuration && isPlaying {
            addLog("播放完成")
            stopTapped()
        }
    }
    
    // MARK: - Event Handling
    
    private func handlePlayEvent(_ event: PTAudioPlayerEvent) {
        switch event {
        case .Playing(let time):
            addLog("播放中: \(String(format: "%.1f", time))秒")
        case .Pause:
            addLog("播放暂停")
        case .Ended:
            addLog("播放结束")
            stopTapped()
        case .Waiting:
            addLog("等待音频数据...")
            statusLabel.text = "状态: 缓冲中"
            statusLabel.textColor = .systemYellow
        case .Error(let error):
            addLog("错误: \(error.localizedDescription)")
            statusLabel.text = "状态: 错误"
            statusLabel.textColor = .systemRed
            stopTapped()
        case .LogError(let message):
            addLog("日志: \(message)")
        default:
            break
        }
    }
    
    // MARK: - Helper Methods
    
    private func updateDeviceLabel() {
        let deviceModel = UIDevice.current.model
        let systemVersion = UIDevice.current.systemVersion
        deviceLabel.text = "设备: \(deviceModel) (iOS \(systemVersion))"
    }
    
    private func addLog(_ message: String) {
        let timestamp = DateFormatter.localizedString(from: Date(), 
                                                     dateStyle: .none, 
                                                     timeStyle: .medium)
        let logMessage = "[\(timestamp)] \(message)\n"
        
        DispatchQueue.main.async {
            self.logTextView.text.append(logMessage)
            
            // 滚动到底部
            let range = NSRange(location: self.logTextView.text.count - 1, length: 1)
            self.logTextView.scrollRangeToVisible(range)
        }
    }
    
    private func resetUI() {
        currentTime = 0
        timeLabel.text = "00:00 / 01:00"
        progressView.progress = 0
        bufferLabel.text = "缓冲区: 0 个数据块"
        bufferLabel.textColor = .lightGray
        
        playButton.isEnabled = true
        playButton.alpha = 1.0
        stopButton.isEnabled = false
        stopButton.alpha = 0.5
    }
    
    private func cleanup() {
        isPlaying = false
        
        // 停止定时器
        updateTimer?.invalidate()
        updateTimer = nil
        
        // 停止播放器
        streamPlayer?.stop()
        
        addLog("清理完成")
    }
    
    // MARK: - Deinitialization
    
    deinit {
        cleanup()
        addLog("视图控制器已释放")
    }
}
