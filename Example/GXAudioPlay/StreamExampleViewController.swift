//
//  StreamExampleViewController.swift
//  GXAudioPlay_Example
//
//  Created by 高广校 on 2026/3/26.
//

import UIKit
import GXAudioPlay

class StreamExampleViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "状态: 未开始"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let bufferLabel: UILabel = {
        let label = UILabel()
        label.text = "缓冲区: 0"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 14)
        label.textColor = .gray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.text = "时间: 0.0s"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 14)
        label.textColor = .gray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let startButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("开始流播放", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let stopButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("停止播放", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        button.alpha = 0.5
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let addDataButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("添加测试数据", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        button.alpha = 0.5
        return button
    }()
    
    private let clearBufferButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("清空缓冲区", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemOrange
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        button.alpha = 0.5
        return button
    }()
    
    private let oneMinuteTestButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("1分钟测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let iphoneXRTestButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("iPhoneXR测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemIndigo
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let logTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.font = .systemFont(ofSize: 12)
        textView.textColor = .darkGray
        textView.backgroundColor = .systemGray6
        textView.layer.cornerRadius = 8
        textView.layer.borderWidth = 1
        textView.layer.borderColor = UIColor.systemGray4.cgColor
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    // MARK: - Properties
    
    private var streamPlayer: GXAudioStreamProtocol?
    private var isPlaying = false
    private var updateTimer: Timer?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "音频流播放示例"
        view.backgroundColor = .white
        
        setupUI()
        setupActions()
        
        // 初始化音频流播放器
        initializeStreamPlayer()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        // 停止播放和定时器
        stopPlayback()
        updateTimer?.invalidate()
        updateTimer = nil
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.addSubview(statusLabel)
        view.addSubview(bufferLabel)
        view.addSubview(timeLabel)
        view.addSubview(startButton)
        view.addSubview(stopButton)
        view.addSubview(addDataButton)
        view.addSubview(clearBufferButton)
        view.addSubview(oneMinuteTestButton)
        view.addSubview(iphoneXRTestButton)
        view.addSubview(logTextView)
        
        NSLayoutConstraint.activate([
            // Status label
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Buffer label
            bufferLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 10),
            bufferLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bufferLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Time label
            timeLabel.topAnchor.constraint(equalTo: bufferLabel.bottomAnchor, constant: 10),
            timeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            timeLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Start button
            startButton.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 30),
            startButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            startButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            startButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Stop button
            stopButton.topAnchor.constraint(equalTo: startButton.bottomAnchor, constant: 15),
            stopButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stopButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stopButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Add data button
            addDataButton.topAnchor.constraint(equalTo: stopButton.bottomAnchor, constant: 15),
            addDataButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addDataButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addDataButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Clear buffer button
            clearBufferButton.topAnchor.constraint(equalTo: addDataButton.bottomAnchor, constant: 15),
            clearBufferButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            clearBufferButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            clearBufferButton.heightAnchor.constraint(equalToConstant: 50),
            
            // One minute test button
            oneMinuteTestButton.topAnchor.constraint(equalTo: clearBufferButton.bottomAnchor, constant: 15),
            oneMinuteTestButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            oneMinuteTestButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            oneMinuteTestButton.heightAnchor.constraint(equalToConstant: 50),
            
            // iPhoneXR test button
            iphoneXRTestButton.topAnchor.constraint(equalTo: oneMinuteTestButton.bottomAnchor, constant: 15),
            iphoneXRTestButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            iphoneXRTestButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            iphoneXRTestButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Log text view
            logTextView.topAnchor.constraint(equalTo: iphoneXRTestButton.bottomAnchor, constant: 20),
            logTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            logTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            logTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupActions() {
        startButton.addTarget(self, action: #selector(startPlayback), for: .touchUpInside)
        stopButton.addTarget(self, action: #selector(stopPlayback), for: .touchUpInside)
        addDataButton.addTarget(self, action: #selector(addTestData), for: .touchUpInside)
        clearBufferButton.addTarget(self, action: #selector(clearBuffer), for: .touchUpInside)
        oneMinuteTestButton.addTarget(self, action: #selector(runOneMinuteTest), for: .touchUpInside)
        iphoneXRTestButton.addTarget(self, action: #selector(runiPhoneXRTest), for: .touchUpInside)
    }
    
    private func initializeStreamPlayer() {
        // 创建音频流播放器
        streamPlayer = GXAudioStreamPlayerFactory.createStreamPlayer()
        
        // 配置音频格式（44.1kHz, 立体声, float32）
        streamPlayer?.configureAudioFormat(sampleRate: 44100, 
                                          channels: 2, 
                                          format: .pcmFormatFloat32)
        
        // 设置播放事件回调
        streamPlayer?.playEventsBlock = { [weak self] event in
            DispatchQueue.main.async {
                self?.handlePlayEvent(event)
            }
        }
        
        addLog("音频流播放器初始化完成")
    }
    
    // MARK: - Actions
    
    @objc private func startPlayback() {
        guard let player = streamPlayer else { return }
        
        isPlaying = true
        
        // 启用按钮
        stopButton.isEnabled = true
        stopButton.alpha = 1.0
        addDataButton.isEnabled = true
        addDataButton.alpha = 1.0
        clearBufferButton.isEnabled = true
        clearBufferButton.alpha = 1.0
        startButton.isEnabled = false
        startButton.alpha = 0.5
        
        // 开始播放（这里模拟流播放，实际应用中应该从网络接收数据）
        player.resume(isSystemControls: false)
        
        // 开始定时器更新UI
        startUpdateTimer()
        
        addLog("开始音频流播放")
        statusLabel.text = "状态: 播放中"
    }
    
    @objc private func stopPlayback() {
        guard let player = streamPlayer else { return }
        
        isPlaying = false
        
        // 禁用按钮
        stopButton.isEnabled = false
        stopButton.alpha = 0.5
        addDataButton.isEnabled = false
        addDataButton.alpha = 0.5
        clearBufferButton.isEnabled = false
        clearBufferButton.alpha = 0.5
        startButton.isEnabled = true
        startButton.alpha = 1.0
        
        // 停止播放
        player.stop()
        
        // 停止定时器
        updateTimer?.invalidate()
        updateTimer = nil
        
        addLog("停止音频流播放")
        statusLabel.text = "状态: 已停止"
    }
    
    @objc private func addTestData() {
        guard let player = streamPlayer else { return }
        
        // 创建测试音频数据（0.2秒的正弦波）
        let sampleRate = 44100.0
        let channels: UInt32 = 2
        let duration = 0.2 // 0.2秒
        let sampleCount = Int(duration * sampleRate)
        
        var samples = [Float](repeating: 0.0, count: sampleCount)
        let frequency = 440.0 // A4音
        
        for i in 0..<sampleCount {
            let time = Double(i) / sampleRate
            samples[i] = Float(sin(2.0 * .pi * frequency * time) * 0.3)
        }
        
        // 转换为PCM数据
        if let pcmData = GXAudioStreamUtils.createPCMData(from: samples,
                                                         sampleRate: sampleRate,
                                                         channels: channels) {
            player.appendAudioData(pcmData)
            addLog("添加测试音频数据: \(pcmData.count) 字节")
        } else {
            addLog("创建测试音频数据失败")
        }
    }
    
    @objc private func clearBuffer() {
        guard let player = streamPlayer else { return }
        
        player.clearBuffer()
        addLog("清空音频缓冲区")
    }
    
    @objc private func runOneMinuteTest() {
        addLog("开始1分钟音频流测试...")
        addLog("此测试将生成并播放1分钟的测试音频流")
        addLog("用于测试长时间音频流播放的稳定性和性能")
        
        // 在后台运行测试，避免阻塞UI
        DispatchQueue.global(qos: .userInitiated).async {
            GXAudioStreamTest.runOneMinuteStreamTest()
            
            DispatchQueue.main.async {
                self.addLog("1分钟音频流测试已在后台启动")
                self.addLog("请查看控制台输出获取详细进度")
            }
        }
    }
    
    @objc private func runiPhoneXRTest() {
        addLog("开始iPhoneXR音频流完整测试...")
        addLog("此测试包含4个部分:")
        addLog("1. 基本音频流功能测试")
        addLog("2. 1分钟长时间音频流测试")
        addLog("3. 不同音频格式兼容性测试")
        addLog("4. 缓冲区压力测试")
        addLog("预计总耗时: 约2分钟")
        
        // 在后台运行测试
        DispatchQueue.global(qos: .userInitiated).async {
            GXAudioStreamiPhoneTest.runCompleteiPhoneTest()
            
            DispatchQueue.main.async {
                self.addLog("iPhoneXR音频流完整测试已完成")
                self.addLog("请查看控制台输出获取详细结果")
            }
        }
    }
    
    // MARK: - Timer
    
    private func startUpdateTimer() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateUI()
        }
    }
    
    private func updateUI() {
        guard let player = streamPlayer else { return }
        
        // 更新缓冲区状态
        let bufferStatus = player.bufferStatus
        bufferLabel.text = "缓冲区: \(bufferStatus.queued)个, 播放中: \(bufferStatus.isPlaying ? "是" : "否")"
        
        // 更新播放时间
        timeLabel.text = String(format: "时间: %.1fs", player.currentTime)
        
        // 如果缓冲区为空且正在播放，添加更多测试数据
        if bufferStatus.queued == 0 && bufferStatus.isPlaying && isPlaying {
            addTestData()
        }
    }
    
    // MARK: - Event Handling
    
    private func handlePlayEvent(_ event: PTAudioPlayerEvent) {
        switch event {
        case .Playing(let time):
            addLog("播放中: \(String(format: "%.1f", time))秒")
        case .Pause:
            addLog("播放暂停")
            statusLabel.text = "状态: 暂停"
        case .Ended:
            addLog("播放结束")
            statusLabel.text = "状态: 结束"
        case .Waiting:
            addLog("等待音频数据...")
            statusLabel.text = "状态: 等待数据"
        case .Error(let error):
            addLog("错误: \(error.localizedDescription)")
            statusLabel.text = "状态: 错误"
        case .LogError(let message):
            addLog("日志: \(message)")
        default:
            break
        }
    }
    
    // MARK: - Logging
    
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
    
    // MARK: - Deinitialization
    
    deinit {
        updateTimer?.invalidate()
        streamPlayer?.stop()
    }
}