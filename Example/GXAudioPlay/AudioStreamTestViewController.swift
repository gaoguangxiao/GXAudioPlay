//
//  AudioStreamTestViewController.swift
//  GXAudioPlay_Example
//
//  Created by 高广校 on 2026/3/26.
//

import UIKit
import GXAudioPlay
import AVFoundation

/// 音频流测试视图控制器 - 类似 AVPlayerViewController 的界面
class AudioStreamTestViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "音频流测试播放器"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textAlignment = .center
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let deviceLabel: UILabel = {
        let label = UILabel()
        label.text = "设备: iPhoneXR"
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .center
        label.textColor = .lightGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statusView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray4.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "状态: 准备就绪"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .systemGreen
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.text = "00:00 / 01:00"
        label.font = .monospacedDigitSystemFont(ofSize: 24, weight: .bold)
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
    
    private let bufferStatusLabel: UILabel = {
        let label = UILabel()
        label.text = "缓冲区: 0 个数据块"
        label.font = .systemFont(ofSize: 12)
        label.textColor = .lightGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let controlStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let playButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("▶️ 开始", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 25
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let pauseButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("⏸️ 暂停", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemOrange
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 25
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        button.alpha = 0.5
        return button
    }()
    
    private let stopButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("⏹️ 停止", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 25
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        button.alpha = 0.5
        return button
    }()
    
    private let testOptionsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.distribution = .fillEqually
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let oneMinuteTestButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("🎵 1分钟测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let formatTestButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("🎛️ 格式测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemIndigo
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let stressTestButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("💥 压力测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemPink
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let logTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.font = .systemFont(ofSize: 12)
        textView.textColor = .lightGray
        textView.backgroundColor = .black.withAlphaComponent(0.8)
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
        label.font = .systemFont(ofSize: 12)
        label.textColor = .lightGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let frequencyLabel: UILabel = {
        let label = UILabel()
        label.text = "频率: 440 Hz"
        label.font = .systemFont(ofSize: 12)
        label.textColor = .lightGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Properties
    
    private var streamPlayer: GXAudioStreamProtocol?
    private var isPlaying = false
    private var currentTime: TimeInterval = 0
    private var totalDuration: TimeInterval = 60.0 // 1分钟
    private var updateTimer: Timer?
    private var audioGeneratorTimer: Timer?
    private var currentFrequency: Double = 440.0
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupAudioSession()
        initializeStreamPlayer()
        setupActions()
        
        // 更新设备标签
        updateDeviceLabel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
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
        view.addSubview(statusView)
        statusView.addSubview(statusLabel)
        view.addSubview(timeLabel)
        view.addSubview(progressView)
        view.addSubview(bufferStatusLabel)
        
        controlStackView.addArrangedSubview(playButton)
        controlStackView.addArrangedSubview(pauseButton)
        controlStackView.addArrangedSubview(stopButton)
        view.addSubview(controlStackView)
        
        testOptionsStackView.addArrangedSubview(oneMinuteTestButton)
        testOptionsStackView.addArrangedSubview(formatTestButton)
        testOptionsStackView.addArrangedSubview(stressTestButton)
        view.addSubview(testOptionsStackView)
        
        view.addSubview(volumeSlider)
        view.addSubview(volumeLabel)
        view.addSubview(frequencyLabel)
        view.addSubview(logTextView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Title label
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Device label
            deviceLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            deviceLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            deviceLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Status view
            statusView.topAnchor.constraint(equalTo: deviceLabel.bottomAnchor, constant: 20),
            statusView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            statusView.heightAnchor.constraint(equalToConstant: 60),
            
            // Status label
            statusLabel.centerXAnchor.constraint(equalTo: statusView.centerXAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            
            // Time label
            timeLabel.topAnchor.constraint(equalTo: statusView.bottomAnchor, constant: 30),
            timeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            timeLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Progress view
            progressView.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 10),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // Buffer status label
            bufferStatusLabel.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: 5),
            bufferStatusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bufferStatusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Control stack view
            controlStackView.topAnchor.constraint(equalTo: bufferStatusLabel.bottomAnchor, constant: 30),
            controlStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            controlStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            controlStackView.heightAnchor.constraint(equalToConstant: 50),
            
            // Test options stack view
            testOptionsStackView.topAnchor.constraint(equalTo: controlStackView.bottomAnchor, constant: 30),
            testOptionsStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            testOptionsStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Volume slider
            volumeSlider.topAnchor.constraint(equalTo: testOptionsStackView.bottomAnchor, constant: 30),
            volumeSlider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            volumeSlider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // Volume label
            volumeLabel.topAnchor.constraint(equalTo: volumeSlider.bottomAnchor, constant: 5),
            volumeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            volumeLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Frequency label
            frequencyLabel.topAnchor.constraint(equalTo: volumeLabel.bottomAnchor, constant: 5),
            frequencyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            frequencyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Log text view
            logTextView.topAnchor.constraint(equalTo: frequencyLabel.bottomAnchor, constant: 20),
            logTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            logTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            logTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            logTextView.heightAnchor.constraint(equalToConstant: 120)
        ])
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.barStyle = .black
        navigationController?.navigationBar.tintColor = .white
        
        let closeButton = UIBarButtonItem(
            title: "关闭",
            style: .plain,
            target: self,
            action: #selector(closeTapped)
        )
        navigationItem.leftBarButtonItem = closeButton
        
        let infoButton = UIBarButtonItem(
            title: "信息",
            style: .plain,
            target: self,
            action: #selector(showInfo)
        )
        navigationItem.rightBarButtonItem = infoButton
    }
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.allowBluetooth, .allowAirPlay])
            try audioSession.setActive(true)
            addLog("音频会话配置成功")
        } catch {
            addLog("音频会话配置失败: \(error.localizedDescription)")
        }
    }
    
    private func initializeStreamPlayer() {
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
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
    }
    
    private func setupActions() {
        playButton.addTarget(self, action: #selector(playTapped), for: .touchUpInside)
        pauseButton.addTarget(self, action: #selector(pauseTapped), for: .touchUpInside)
        stopButton.addTarget(self, action: #selector(stopTapped), for: .touchUpInside)
        
        oneMinuteTestButton.addTarget(self, action: #selector(oneMinuteTestTapped), for: .touchUpInside)
        formatTestButton.addTarget(self, action: #selector(formatTestTapped), for: .touchUpInside)
        stressTestButton.addTarget(self, action: #selector(stressTestTapped), for: .touchUpInside)
        
        volumeSlider.addTarget(self, action: #selector(volumeChanged), for: .valueChanged)
    }
    
    // MARK: - Actions
    
    @objc private func closeTapped() {
        cleanup()
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func showInfo() {
        let alert = UIAlertController(
            title: "音频流测试信息",
            message: """
            设备: iPhoneXR
            测试内容: 1分钟音频流播放
            音频格式: 44.1kHz 立体声 Float32
            测试目的: 验证长时间音频流播放稳定性
            
            操作说明:
            1. 点击"开始"按钮开始播放
            2. 使用下方按钮进行不同测试
            3. 实时查看缓冲区和播放状态
            """,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    @objc private func playTapped() {
        guard let player = streamPlayer else { return }
        
        isPlaying = true
        player.resume(isSystemControls: false)
        
        // 启用/禁用按钮
        playButton.isEnabled = false
        playButton.alpha = 0.5
        pauseButton.isEnabled = true
        pauseButton.alpha = 1.0
        stopButton.isEnabled = true
        stopButton.alpha = 1.0
        
        // 开始更新定时器
        startUpdateTimer()
        
        addLog("开始播放音频流")
        statusLabel.text = "状态: 播放中"
        statusLabel.textColor = .systemGreen
    }
    
    @objc private func pauseTapped() {
        guard let player = streamPlayer else { return }
        
        isPlaying = false
        player.pause(isSystemControls: false)
        
        // 启用/禁用按钮
        playButton.isEnabled = true
        playButton.alpha = 1.0
        pauseButton.isEnabled = false
        pauseButton.alpha = 0.5
        
        // 停止音频生成
        stopAudioGeneration()
        
        addLog("暂停播放")
        statusLabel.text = "状态: 暂停"
        statusLabel.textColor = .systemOrange
    }
    
    @objc private func stopTapped() {
        cleanup()
        
        addLog("停止播放")
        statusLabel.text = "状态: 已停止"
        statusLabel.textColor = .systemRed
        
        // 重置UI
        resetUI()
    }
    
    @objc private func oneMinuteTestTapped() {
        addLog("开始1分钟音频流测试...")
        addLog("将生成并播放1分钟的测试音频")
        
        // 先停止当前播放
        cleanup()
        
        // 重新初始化播放器
        initializeStreamPlayer()
        
        // 开始1分钟测试
        startOneMinuteTest()
        
        // 自动开始播放
        playTapped()
    }
    
    @objc private func formatTestTapped() {
        let alert = UIAlertController(
            title: "选择音频格式",
            message: "选择要测试的音频格式",
            preferredStyle: .actionSheet
        )
        
        let formats = [
            ("CD质量 (44.1kHz 立体声 Float32)", 44100.0, 2, AVAudioCommonFormat.pcmFormatFloat32),
            ("高保真 (48kHz 立体声 Float32)", 48000.0, 2, AVAudioCommonFormat.pcmFormatFloat32),
            ("语音质量 (16kHz 单声道 Int16)", 16000.0, 1, AVAudioCommonFormat.pcmFormatInt16),
            ("电话质量 (8kHz 单声道 Int16)", 8000.0, 1, AVAudioCommonFormat.pcmFormatInt16)
        ]
        
        for (name, sampleRate, channels, format) in formats {
            alert.addAction(UIAlertAction(title: name, style: .default) { _ in
                self.testAudioFormat(sampleRate: sampleRate, 
                                   channels: UInt32(channels), 
                                   format: format)
            })
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        // 为iPad适配
        if let popover = alert.popoverPresentationController {
            popover.sourceView = formatTestButton
            popover.sourceRect = formatTestButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    @objc private func stressTestTapped() {
        addLog("开始压力测试...")
        addLog("将快速发送大量音频数据测试缓冲区处理能力")
        
        // 先停止当前播放
        cleanup()
        
        // 重新初始化播放器
        initializeStreamPlayer()
        
        // 开始压力测试
        startStressTest()
        
        // 自动开始播放
        playTapped()
    }
    
    @objc private func volumeChanged() {
        let volume = volumeSlider.value
        streamPlayer?.volume = volume
        volumeLabel.text = String(format: "音量: %.0f%%", volume * 100)
        addLog("音量调整到: \(Int(volume * 100))%")
    }
    
    // MARK: - Test Methods
    
    private func startOneMinuteTest() {
        totalDuration = 60.0 // 1分钟
        currentTime = 0
        
        // 开始生成音频数据
        startAudioGeneration()
        
        addLog("1分钟测试已启动")
        addLog("将生成变化的频率音频")
    }
    
    private func testAudioFormat(sampleRate: Double, channels: UInt32, format: AVAudioCommonFormat) {
        addLog("测试音频格式: \(sampleRate)Hz, \(channels)声道")
        
        // 停止当前播放
        cleanup()
        
        // 使用新格式重新初始化
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        streamPlayer?.configureAudioFormat(sampleRate: sampleRate,
                                          channels: channels,
                                          format: format)
        
        streamPlayer?.playEventsBlock = { [weak self] event in
            DispatchQueue.main.async {
                self?.handlePlayEvent(event)
            }
        }
        
        streamPlayer?.volume = Float(volumeSlider.value)
        
        addLog("音频格式已切换")
        
        // 开始生成测试音频
        startAudioGeneration()
        
        // 自动开始播放
        playTapped()
    }
    
    private func startStressTest() {
        addLog("压力测试: 快速发送音频数据")
        
        // 使用更快的生成速度
        let chunkDuration = 0.1 // 0.1秒每个数据块
        let chunksPerSecond = Int(1.0 / chunkDuration)
        
        audioGeneratorTimer = Timer.scheduledTimer(withTimeInterval: chunkDuration, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.streamPlayer else { return }
            
            // 生成随机频率的音频数据
            let frequency = 440.0 + Double.random(in: -200...200)
            let audioData = self.createAudioChunk(duration: chunkDuration, frequency: frequency)
            player.appendAudioData(audioData)
            
            // 更新频率显示
            DispatchQueue.main.async {
                self.frequencyLabel.text = String(format: "频率: %.0f Hz", frequency)
            }
            
            // 每10个数据块记录一次
            if Int.random(in: 0...9) == 0 {
                self.addLog("压力测试: 发送频率 \(Int(frequency))Hz 数据块")
            }
        }
    }
    
    private func startAudioGeneration() {
        let chunkDuration = 0.5 // 0.5秒每个数据块
        
        audioGeneratorTimer = Timer.scheduledTimer(withTimeInterval: chunkDuration, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.streamPlayer else { return }
            
            // 生成变化的频率
            self.currentFrequency = 440.0 + 100.0 * sin(2.0 * .pi * 0.1 * self.currentTime)
            
            let audioData = self.createAudioChunk(duration: chunkDuration, frequency: self.currentFrequency)
            player.appendAudioData(audioData)
            
            // 更新频率显示
            DispatchQueue.main.async {
                self.frequencyLabel.text = String(format: "频率: %.0f Hz", self.currentFrequency)
            }
        }
    }
    
    private func stopAudioGeneration() {
        audioGeneratorTimer?.invalidate()
        audioGeneratorTimer = nil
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
        
        // 更新缓冲区状态
        let bufferStatus = player.bufferStatus
        bufferStatusLabel.text = "缓冲区: \(bufferStatus.queued) 个数据块"
        
        // 检查缓冲区状态
        if bufferStatus.queued < 3 && isPlaying {
            bufferStatusLabel.textColor = .systemYellow
        } else if bufferStatus.queued > 20 {
            bufferStatusLabel.textColor = .systemRed
        } else {
            bufferStatusLabel.textColor = .lightGray
        }
        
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
        case .LogError(let message):
            addLog("日志: \(message)")
        default:
            break
        }
    }
    
    // MARK: - Helper Methods
    
    private func createAudioChunk(duration: Double, frequency: Double) -> Data {
        let sampleRate = 44100.0
        let channels: UInt32 = 2
        let sampleCount = Int(duration * sampleRate)
        
        var samples = [Float](repeating: 0.0, count: sampleCount)
        
        for i in 0..<sampleCount {
            let time = Double(i) / sampleRate
            samples[i] = Float(sin(2.0 * .pi * frequency * time) * 0.25) // 降低音量
        }
        
        if let pcmData = GXAudioStreamUtils.createPCMData(from: samples,
                                                         sampleRate: sampleRate,
                                                         channels: channels) {
            return pcmData
        }
        
        return Data()
    }
    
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
        bufferStatusLabel.text = "缓冲区: 0 个数据块"
        bufferStatusLabel.textColor = .lightGray
        
        playButton.isEnabled = true
        playButton.alpha = 1.0
        pauseButton.isEnabled = false
        pauseButton.alpha = 0.5
        stopButton.isEnabled = false
        stopButton.alpha = 0.5
    }
    
    private func cleanup() {
        isPlaying = false
        
        // 停止定时器
        updateTimer?.invalidate()
        updateTimer = nil
        
        stopAudioGeneration()
        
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
