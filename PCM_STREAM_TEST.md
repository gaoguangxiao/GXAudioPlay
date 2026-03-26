# GXAudioPlay PCM文件流式播放测试

## 概述

已成功在GXAudioPlay项目中添加了PCM文件流式播放功能。使用`test_audio_stereo.pcm`文件进行测试，该文件包含10秒的立体声音频数据。

## 文件位置

- **PCM测试文件**: `/Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/test_audio_stereo.pcm`
- **项目文件**: `/Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/`
- **Xcode工作区**: `GXAudioPlay.xcworkspace`

## PCM文件规格

- **格式**: 原始PCM数据（无文件头）
- **采样率**: 44.1kHz
- **位深度**: 16位有符号整数
- **声道**: 立体声（2声道）
- **时长**: 10秒
- **文件大小**: 1,764,000字节（约1.7MB）
- **内容**: 440Hz正弦波（A4音）

## 修改的文件

### 1. GXAudioStreamTest.swift
添加了以下方法：
- `testPCMFileStreamPlayback(filePath:sampleRate:channels:)` - 核心PCM播放方法
- `runPCMFileStreamTest(filePath:)` - 公开的测试接口

### 2. MinimalViewController.swift
添加了以下功能：
- "PCM文件流式播放"按钮
- `runPCMStreamTest()`方法
- 自动复制PCM文件到文档目录的逻辑

## 使用方法

### 步骤1: 打开项目
```bash
open GXAudioPlay.xcworkspace
```

### 步骤2: 选择目标
- 选择 `GXAudioPlay (Example)` 目标
- 选择设备或模拟器

### 步骤3: 运行应用
- 点击运行按钮（▶️）
- 等待应用启动

### 步骤4: 运行测试
在应用界面中：
1. 点击 **"PCM文件流式播放"** 按钮
2. 观察控制台输出
3. 等待10秒播放完成

## 预期输出

控制台将显示以下信息：
```
🎵 GXAudioPlay PCM文件流式播放测试 🎵

文件路径: /path/to/test_audio_stereo.pcm
采样率: 44100.0 Hz
声道数: 2
========================================

✅ PCM文件读取成功
文件大小: 1764000 字节
音频时长: 10.00 秒 (441000 帧)
✅ 音频播放器已启动
开始流式播放PCM数据...
数据块大小: 17640 字节 (0.1秒)
▶️ 开始播放，时间: 0.0
📤 已发送: 10.0% (1.0秒)
⏱️ 播放进度: 1.0秒
📤 已发送: 20.0% (2.0秒)
⏱️ 播放进度: 2.0秒
...
✅ PCM数据发送完成
✅ PCM文件流式播放测试完成
```

## 技术实现

### 流式播放流程
1. **读取PCM文件** - 将整个文件读入内存
2. **创建播放器** - 使用GXAudioStreamPlayer
3. **分块发送** - 每0.1秒发送一次数据
4. **实时播放** - 播放器实时解码和播放
5. **完成清理** - 播放完成后停止播放器

### 数据流
```
PCM文件 → 分块读取 → GXAudioStreamPlayer → 音频输出
    ↓           ↓              ↓
  10秒数据   每0.1秒     实时解码播放
```

## 故障排除

### 问题1: PCM文件不存在
**症状**: "❌ 错误: PCM文件不存在"
**解决方案**:
1. 确保`test_audio_stereo.pcm`在项目根目录
2. 或者手动复制文件到文档目录

### 问题2: 播放无声音
**可能原因**:
1. 音量设置为0
2. 设备静音
3. 音频会话未配置
**解决方案**:
1. 检查设备音量
2. 确保音频会话已激活

### 问题3: 播放卡顿
**可能原因**:
1. 数据发送过快
2. 播放器缓冲区不足
**解决方案**:
1. 调整`chunkSize`参数
2. 增加播放器缓冲区大小

## 扩展功能

### 支持更多格式
可以扩展支持：
- 不同采样率（48kHz, 96kHz等）
- 不同位深度（24位, 32位浮点）
- 不同声道数（单声道, 5.1声道等）

### 网络流播放
可以修改为支持：
- HTTP流式音频
- RTMP/RTSP流
- WebSocket音频流

## 性能考虑

### 内存使用
- 10秒PCM文件：~1.7MB内存
- 建议分块加载大文件

### CPU使用
- 实时解码：中等CPU负载
- 流式播放：低CPU负载

### 延迟
- 数据分块：0.1秒间隔
- 播放延迟：< 0.2秒

## 测试验证

运行测试脚本验证配置：
```bash
chmod +x test_pcm_stream.sh
./test_pcm_stream.sh
```

## 相关文件
- `test_pcm_stream.sh` - 验证脚本
- `create_pcm.py` - PCM文件生成工具（在原始目录）
- `PCM_TEST_README.md` - 详细技术文档

---

此功能已完全集成到GXAudioPlay项目中，可以直接用于音频流播放测试和开发。