//
//  MinimalViewController.swift
//  GXAudioPlay_Example
//
//  Created by 高广校 on 2026/3/26.
//

import UIKit
import GXAudioPlay

class MinimalViewController: UIViewController {
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "GXAudioPlay iPhoneXR 测试"
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textAlignment = .center
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let oneMinuteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("🎵 运行1分钟音频流测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let completeTestButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("📱 运行完整iPhoneXR测试", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let logTextView: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.font = .systemFont(ofSize: 14)
        textView.textColor = .lightGray
        textView.backgroundColor = .black.withAlphaComponent(0.7)
        textView.layer.cornerRadius = 8
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        addLog("应用启动完成")
        addLog("点击按钮开始测试")
        addLog("测试输出将在Xcode控制台显示")
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        
        view.addSubview(titleLabel)
        view.addSubview(oneMinuteButton)
//        view.addSubview(pcmStreamButton)
        view.addSubview(completeTestButton)
        view.addSubview(logTextView)
        
        setupConstraints()
        setupActions()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            oneMinuteButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 60),
            oneMinuteButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            oneMinuteButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            oneMinuteButton.heightAnchor.constraint(equalToConstant: 50),
            
//            pcmStreamButton.topAnchor.constraint(equalTo: oneMinuteButton.bottomAnchor, constant: 20),
//            pcmStreamButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
//            pcmStreamButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
//            pcmStreamButton.heightAnchor.constraint(equalToConstant: 50),
            
            completeTestButton.topAnchor.constraint(equalTo: oneMinuteButton.bottomAnchor, constant: 20),
            completeTestButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            completeTestButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            completeTestButton.heightAnchor.constraint(equalToConstant: 50),
            
            logTextView.topAnchor.constraint(equalTo: completeTestButton.bottomAnchor, constant: 40),
            logTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            logTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            logTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupActions() {
        oneMinuteButton.addTarget(self, action: #selector(runOneMinuteTest), for: .touchUpInside)
        completeTestButton.addTarget(self, action: #selector(runCompleteTest), for: .touchUpInside)
    }
    
    let test = GXAudioStreamTest()
    
    @objc private func runOneMinuteTest() {
        addLog("开始运行1分钟音频流测试...")
        addLog("请查看Xcode控制台输出 (⌘ + ⇧ + C)")
        
        oneMinuteButton.isEnabled = false
        oneMinuteButton.alpha = 0.5
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            // 创建测试实例并运行测试
//            let test = GXAudioStreamTest()
            if let pathstr = Bundle.main.path(forResource: "test_audio_stereo", ofType: "pcm") {
//                self?.test.runPCMFileStreamTest(filePath: pathstr)
            }
            self?.test.testAudioStreamPlayback()
            
            
            DispatchQueue.main.async {
                self?.oneMinuteButton.isEnabled = true
                self?.oneMinuteButton.alpha = 1.0
                self?.addLog("1分钟测试完成")
                self?.addLog("请查看Xcode控制台中的详细结果")
            }
        }
    }
    
    @objc private func runCompleteTest() {
        addLog("开始运行完整iPhoneXR测试套件...")
        addLog("请查看Xcode控制台输出 (⌘ + ⇧ + C)")
        
        completeTestButton.isEnabled = false
        completeTestButton.alpha = 0.5
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            // 创建测试实例并运行完整测试
//            let test = GXAudioStreamiPhoneTest()
            GXAudioStreamiPhoneTest.runCompleteiPhoneTest()
            
            DispatchQueue.main.async {
                self?.completeTestButton.isEnabled = true
                self?.completeTestButton.alpha = 1.0
                self?.addLog("完整测试套件完成")
                self?.addLog("请查看Xcode控制台中的详细结果")
            }
        }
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
}
