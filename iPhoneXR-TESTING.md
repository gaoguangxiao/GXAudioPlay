# iPhoneXR 音频流功能测试指南

## 概述

本文档指导如何在 iPhoneXR 设备上测试 GXAudioPlay 的音频流功能，特别是1分钟长时间音频流播放测试。

## 测试准备

### 1. 环境要求
- iPhoneXR 设备（iOS 13.0+）
- Xcode 12.0+
- 已安装 GXAudioPlay 0.9.0+
- 确保设备音量适中

### 2. 项目配置
1. 打开 `GXAudioPlay.xcworkspace`
2. 选择 `GXAudioPlay_Example` 目标
3. 选择 iPhoneXR 作为运行设备
4. 确保所有依赖已正确安装

## 测试方法

### 方法1：使用示例应用测试

#### 步骤：
1. 运行示例应用
2. 进入 "音频流播放示例" 页面
3. 点击 "1分钟测试" 按钮
4. 观察音频输出和日志

#### 预期结果：
- 听到1分钟的测试音频（变化的频率）
- 控制台输出进度信息
- 无错误或崩溃

### 方法2：直接调用测试API

在代码中直接调用测试方法：

```swift
import GXAudioPlay

// 运行1分钟音频流测试
GXAudioStreamTest.runOneMinuteStreamTest()

// 或运行完整的iPhoneXR测试套件
GXAudioStreamiPhoneTest.runCompleteiPhoneTest()
```

### 方法3：自定义测试

创建自定义测试场景：

```swift
class CustomiPhoneTest {
    func testCustomStream() {
        let streamPlayer = GXAudioStreamPlayer()
        streamPlayer.configureAudioFormat(sampleRate: 44100, 
                                         channels: 2, 
                                         format: .pcmFormatFloat32)
        
        // 生成1分钟音频数据
        for i in 0..<120 { // 120个0.5秒数据块 = 60秒
            let frequency = 440.0 + Double(i) * 2.0 // 逐渐变化的频率
            let audioData = createAudioChunk(frequency: frequency)
            streamPlayer.appendAudioData(audioData)
            
            // 每0.5秒发送一次数据
            Thread.sleep(forTimeInterval: 0.5)
        }
    }
}
```

## 测试内容

### 1. 基本功能测试
- ✅ 音频流播放器初始化
- ✅ 音频格式配置
- ✅ 音频数据追加
- ✅ 播放控制（播放/暂停/停止）
- ✅ 事件回调

### 2. 1分钟长时间测试
- ✅ 连续60秒音频流播放
- ✅ 缓冲区管理
- ✅ 内存使用监控
- ✅ 性能稳定性

### 3. 音频格式测试
- ✅ 44.1kHz 立体声 Float32（CD质量）
- ✅ 48kHz 立体声 Float32（高保真）
- ✅ 22.05kHz 立体声 Int16（中等质量）
- ✅ 16kHz 单声道 Int16（语音质量）
- ✅ 8kHz 单声道 Int16（电话质量）

### 4. 压力测试
- ✅ 快速数据发送
- ✅ 缓冲区溢出处理
- ✅ 错误恢复能力

## 监控指标

### 音频质量
- 是否有杂音或爆音
- 是否有卡顿或延迟
- 频率变化是否平滑

### 性能指标
- CPU 使用率
- 内存使用情况
- 电池消耗
- 缓冲区状态

### 稳定性
- 是否有崩溃
- 是否有内存泄漏
- 错误处理是否恰当

## 故障排除

### 常见问题

#### 问题1：没有声音
**可能原因：**
- 设备音量静音
- 音频会话未正确配置
- 音频格式不匹配

**解决方案：**
```swift
// 检查音频会话
do {
    let audioSession = AVAudioSession.sharedInstance()
    try audioSession.setCategory(.playback)
    try audioSession.setActive(true)
} catch {
    print("音频会话配置失败: \(error)")
}

// 检查设备音量
let volume = AVAudioSession.sharedInstance().outputVolume
print("当前音量: \(volume)")
```

#### 问题2：播放卡顿
**可能原因：**
- 缓冲区不足
- CPU 负载过高
- 数据发送过快

**解决方案：**
```swift
// 监控缓冲区状态
let status = streamPlayer.bufferStatus
if status.queued < 3 {
    print("警告: 缓冲区不足")
    // 增加数据发送频率或减少数据块大小
}

// 调整数据块大小
let optimalChunkSize = GXAudioStreamUtils.calculateBufferSize(
    duration: 0.2, // 0.2秒数据块
    sampleRate: 44100,
    channels: 2,
    format: .pcmFormatFloat32
)
```

#### 问题3：内存使用过高
**可能原因：**
- 缓冲区未及时清理
- 音频数据累积过多
- 内存泄漏

**解决方案：**
```swift
// 定期清理缓冲区
streamPlayer.clearBuffer()

// 监控内存使用
func checkMemoryUsage() {
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
    
    let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
            task_info(mach_task_self_,
                     task_flavor_t(MACH_TASK_BASIC_INFO),
                     $0,
                     &count)
        }
    }
    
    if kerr == KERN_SUCCESS {
        let usedMB = Float(info.resident_size) / 1024.0 / 1024.0
        print("内存使用: \(usedMB) MB")
    }
}
```

## 测试报告模板

### 测试环境
- 设备：iPhoneXR
- iOS 版本：______
- GXAudioPlay 版本：0.9.0
- 测试时间：______

### 测试结果

#### 基本功能测试
- [ ] 音频播放正常
- [ ] 播放控制正常
- [ ] 事件回调正常
- [ ] 错误处理正常

#### 1分钟长时间测试
- [ ] 完整播放60秒
- [ ] 无卡顿或延迟
- [ ] 缓冲区管理正常
- [ ] 内存使用稳定

#### 音频格式测试
- [ ] 44.1kHz 立体声 Float32
- [ ] 48kHz 立体声 Float32
- [ ] 22.05kHz 立体声 Int16
- [ ] 16kHz 单声道 Int16
- [ ] 8kHz 单声道 Int16

#### 压力测试
- [ ] 快速数据发送正常
- [ ] 缓冲区溢出处理正常
- [ ] 错误恢复正常

### 性能指标
- 平均 CPU 使用率：______%
- 峰值内存使用：______ MB
- 平均缓冲区大小：______ 个数据块
- 数据速率：______ KB/s

### 问题记录
1. ______
2. ______
3. ______

### 建议
1. ______
2. ______
3. ______

## 联系方式

如有问题，请联系：
- 邮箱：gaoguangxiao125@sina.com
- GitHub Issues: [https://github.com/gaoguangxiao/GXAudioPlay/issues](https://github.com/gaoguangxiao/GXAudioPlay/issues)

## 更新日志

### 2026-03-26
- 创建 iPhoneXR 测试指南
- 添加1分钟音频流测试功能
- 添加完整的测试套件
- 添加故障排除指南