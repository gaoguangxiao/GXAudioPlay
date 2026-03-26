#!/bin/bash

echo "=== GXAudioPlay PCM流式播放测试 ==="
echo ""

# 检查PCM文件
PCM_FILE="test_audio_stereo.pcm"
if [ ! -f "$PCM_FILE" ]; then
    echo "❌ 错误: PCM文件不存在: $PCM_FILE"
    echo "请确保test_audio_stereo.pcm文件在项目根目录"
    exit 1
fi

echo "✅ PCM文件存在: $PCM_FILE"
echo "文件大小: $(ls -lh "$PCM_FILE" | awk '{print $5}')"
echo ""

# 检查文件格式
echo "📊 PCM文件信息:"
echo "  格式: 原始PCM数据"
echo "  采样率: 44.1kHz"
echo "  位深度: 16位"
echo "  声道: 立体声 (2声道)"
echo "  时长: 10秒"
echo ""

# 计算文件大小验证
FILE_SIZE=$(stat -f%z "$PCM_FILE")
EXPECTED_SIZE=$((10 * 44100 * 2 * 2))  # 10秒 * 44.1kHz * 2字节 * 2声道
echo "📈 文件大小验证:"
echo "  实际大小: $FILE_SIZE 字节"
echo "  预期大小: $EXPECTED_SIZE 字节"

if [ $FILE_SIZE -eq $EXPECTED_SIZE ]; then
    echo "  ✅ 文件大小正确"
else
    echo "  ⚠️  文件大小不匹配，但可能仍然可用"
fi

echo ""
echo "🎵 测试准备完成"
echo ""
echo "使用方法:"
echo "1. 打开Xcode项目: GXAudioPlay.xcworkspace"
echo "2. 选择目标: GXAudioPlay (Example)"
echo "3. 运行到设备或模拟器"
echo "4. 点击 'PCM文件流式播放' 按钮"
echo ""
echo "测试将播放10秒的立体声音频流"
echo ""

# 检查项目文件
echo "📁 项目文件检查:"
if [ -f "GXAudioPlay.xcworkspace" ]; then
    echo "  ✅ GXAudioPlay.xcworkspace 存在"
else
    echo "  ❌ GXAudioPlay.xcworkspace 不存在"
fi

if [ -f "Example/GXAudioPlay/MinimalViewController.swift" ]; then
    echo "  ✅ MinimalViewController.swift 存在"
    
    # 检查是否已添加PCM按钮
    if grep -q "PCM文件流式播放" "Example/GXAudioPlay/MinimalViewController.swift"; then
        echo "  ✅ PCM按钮已添加到MinimalViewController"
    else
        echo "  ❌ PCM按钮未添加到MinimalViewController"
    fi
else
    echo "  ❌ MinimalViewController.swift 不存在"
fi

if [ -f "GXAudioPlay/Classes/GXAudioStreamTest.swift" ]; then
    echo "  ✅ GXAudioStreamTest.swift 存在"
    
    # 检查是否已添加PCM播放方法
    if grep -q "testPCMFileStreamPlayback" "GXAudioPlay/Classes/GXAudioStreamTest.swift"; then
        echo "  ✅ PCM播放方法已添加到GXAudioStreamTest"
    else
        echo "  ❌ PCM播放方法未添加到GXAudioStreamTest"
    fi
else
    echo "  ❌ GXAudioStreamTest.swift 不存在"
fi

echo ""
echo "=== 测试脚本完成 ==="