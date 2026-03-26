#!/bin/bash

# 脚本：添加Swift文件到Xcode项目
# 使用方法：./add_files_to_xcode.sh

set -e

PROJECT_PATH="/Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/Example/GXAudioPlay.xcodeproj"
PROJECT_NAME="GXAudioPlay_Example"
TARGET_NAME="GXAudioPlay_Example"

echo "正在添加文件到Xcode项目: $PROJECT_PATH"

# 检查项目文件是否存在
if [ ! -d "$PROJECT_PATH" ]; then
    echo "错误: 项目文件不存在: $PROJECT_PATH"
    exit 1
fi

# 需要添加的文件列表
FILES=(
    "AudioStreamTestViewController.swift"
    "StreamExampleViewController.swift"
)

# 检查文件是否存在
for file in "${FILES[@]}"; do
    FILE_PATH="/Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/Example/GXAudioPlay/$file"
    if [ ! -f "$FILE_PATH" ]; then
        echo "警告: 文件不存在: $FILE_PATH"
    else
        echo "找到文件: $FILE_PATH"
    fi
done

echo ""
echo "请按照以下步骤在Xcode中添加文件："
echo ""
echo "方法1: 使用Xcode界面添加"
echo "1. 打开 GXAudioPlay.xcworkspace"
echo "2. 在项目导航器中，右键点击 'GXAudioPlay_Example' 组"
echo "3. 选择 'Add Files to \"GXAudioPlay_Example\"...'"
echo "4. 选择以下文件："
for file in "${FILES[@]}"; do
    echo "   - $file"
done
echo "5. 确保勾选 'Copy items if needed'"
echo "6. 确保勾选 'Add to targets: GXAudioPlay_Example'"
echo "7. 点击 'Add'"
echo ""
echo "方法2: 使用命令行工具（如果已安装xcode-select）"
echo "1. 确保已安装 xcode-select: xcode-select --install"
echo "2. 可以使用 xcodebuild 或手动编辑 .pbxproj 文件"
echo ""
echo "方法3: 最简单的方法 - 直接拖拽"
echo "1. 打开 Finder，找到文件"
echo "2. 拖拽文件到 Xcode 的项目导航器中"
echo "3. 确保勾选正确的目标"
echo ""
echo "添加文件后，请检查："
echo "1. 文件是否出现在项目导航器中"
echo "2. 文件是否属于 'GXAudioPlay_Example' 目标"
echo "3. 编译项目是否有错误"
echo ""
echo "如果遇到编译错误，可能需要添加必要的导入："
echo "在 ViewController.swift 顶部添加："
echo "import GXAudioPlay"
echo ""
echo "完成添加后，运行应用测试功能。"