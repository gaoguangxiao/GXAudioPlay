# 在Xcode中添加新文件的步骤

## 问题
新创建的Swift文件（AudioStreamTestViewController.swift, StreamExampleViewController.swift）没有显示在Xcode项目中。

## 解决方案

### 方法1：使用Xcode界面添加（推荐）

#### 步骤1：打开项目
1. 打开 `GXAudioPlay.xcworkspace`（注意：是 `.xcworkspace`，不是 `.xcodeproj`）
2. 等待Xcode加载完成

#### 步骤2：添加 AudioStreamTestViewController.swift
1. 在Xcode左侧的项目导航器中，找到 `GXAudioPlay_Example` 组
2. 右键点击 `GXAudioPlay_Example`
3. 选择 **"Add Files to 'GXAudioPlay_Example'..."**
4. 导航到文件位置：`/Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/Example/GXAudioPlay/`
5. 选择 `AudioStreamTestViewController.swift`
6. 确保勾选选项：
   - [x] **Copy items if needed**
   - [x] **Add to targets: GXAudioPlay_Example**
7. 点击 **"Add"**

#### 步骤3：添加 StreamExampleViewController.swift
重复步骤2，选择 `StreamExampleViewController.swift`

#### 步骤4：验证添加成功
1. 在项目导航器中，应该能看到这两个文件
2. 点击文件，在右侧的文件检查器中，确保 **Target Membership** 中勾选了 `GXAudioPlay_Example`

### 方法2：拖拽添加（最简单）

#### 步骤1：打开Finder和Xcode
1. 打开Finder，导航到：`/Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/Example/GXAudioPlay/`
2. 打开Xcode，打开 `GXAudioPlay.xcworkspace`

#### 步骤2：拖拽文件
1. 在Finder中，选择两个文件：
   - `AudioStreamTestViewController.swift`
   - `StreamExampleViewController.swift`
2. 拖拽这两个文件到Xcode的项目导航器中，放在 `GXAudioPlay_Example` 组内
3. 在弹出的对话框中，确保勾选：
   - [x] **Copy items if needed**
   - [x] **Add to targets: GXAudioPlay_Example**
4. 点击 **"Finish"**

### 方法3：使用终端命令

如果您熟悉命令行，可以运行：

```bash
cd /Users/gaoguangxiao/Documents/GitHub/GXAudioPlay
./add_files_to_xcode.sh
```

然后按照脚本输出的说明操作。

## 验证步骤

### 1. 检查文件是否添加成功
在Xcode中：
1. 展开 `GXAudioPlay_Example` 组
2. 应该能看到：
   - `AppDelegate.swift`
   - `ViewController.swift`
   - `AudioStreamTestViewController.swift` ✓
   - `StreamExampleViewController.swift` ✓

### 2. 检查目标成员资格
1. 点击 `AudioStreamTestViewController.swift`
2. 在右侧面板中，找到 **Target Membership**
3. 确保 `GXAudioPlay_Example` 被勾选 ✓

### 3. 尝试编译
1. 按 **⌘ + B** 编译项目
2. 应该没有编译错误
3. 如果有错误，通常是缺少导入语句

## 常见问题解决

### 问题1：编译错误 "No such module 'GXAudioPlay'"
**解决方案：**
在 `AudioStreamTestViewController.swift` 和 `StreamExampleViewController.swift` 文件顶部添加：
```swift
import GXAudioPlay
```

### 问题2：编译错误 "Use of undeclared type"
**解决方案：**
1. 确保文件已添加到正确的目标
2. 清理项目：**Product > Clean Build Folder (⇧ + ⌘ + K)**
3. 重新编译：**⌘ + B**

### 问题3：文件在项目中但显示为红色
**解决方案：**
1. 文件引用丢失，需要重新添加
2. 删除红色文件引用（右键 > Delete > Remove Reference）
3. 重新按照上述步骤添加文件

## 测试功能

添加文件成功后：

### 1. 运行应用
1. 选择 iPhoneXR 作为运行设备
2. 点击运行按钮（▶️）
3. 应用应该正常启动

### 2. 测试音频流功能
1. 在主界面点击 **"🎵 音频流测试"**
2. 应该进入 `AudioStreamTestViewController`
3. 测试1分钟音频流播放

### 3. 测试流示例
1. 在主界面点击 **"📱 流示例界面"**
2. 应该进入 `StreamExampleViewController`
3. 测试基本的音频流功能

## 文件位置确认

确保文件在以下位置：
```
/Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/Example/GXAudioPlay/
├── AppDelegate.swift
├── ViewController.swift
├── AudioStreamTestViewController.swift  ✓
└── StreamExampleViewController.swift    ✓
```

## 如果仍然有问题

### 1. 检查工作空间
确保打开的是 `.xcworkspace` 文件，而不是 `.xcodeproj` 文件。

### 2. 重置Xcode缓存
1. 退出Xcode
2. 删除派生数据：
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData
   ```
3. 重新打开Xcode

### 3. 重新安装依赖
1. 关闭Xcode
2. 在终端中：
   ```bash
   cd /Users/gaoguangxiao/Documents/GitHub/GXAudioPlay/Example
   pod deintegrate
   pod install
   ```
3. 重新打开 `GXAudioPlay.xcworkspace`

## 联系支持

如果问题仍然存在，请提供：
1. Xcode版本号
2. 具体的错误信息
3. 屏幕截图

联系方式：
- 邮箱：gaoguangxiao125@sina.com
- GitHub Issues: [https://github.com/gaoguangxiao/GXAudioPlay/issues](https://github.com/gaoguangxiao/GXAudioPlay/issues)