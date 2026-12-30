[Français](README.md) | [English](README.en.md) | [简体中文](README.cn.md) | [Русский](README.ru.md)

# TouchTune

> 如果你来到这里，你可能也会对 [automix-intel](https://github.com/myvoow/automix-intel) 感兴趣：在 Intel Mac 上启用 Apple Music 的 AutoMix。

在触控栏（Touch Bar）上显示 Apple Music：封面、歌名、进度和播放按钮。

![AutoMix 混音时的 TouchTune](docs/automix.gif)

当 AutoMix（“自动过渡”）混合两首歌时，一滴 Liquid Glass（液态玻璃）会带着下一首歌的封面穿过进度条，混音持续多久，动画就持续多久。

TouchTune 通过读取“音乐”写入 macOS 日志的内容来判断混音何时开始。它不会修改“音乐”，也不会向互联网发送任何数据。

## 系统要求

- 带触控栏的 MacBook Pro
- macOS 15 或更高版本。水滴动画需要 macOS 26 和管理员账户，否则只有简单的淡入淡出效果。

## 安装

1. 下载 [TouchTune.zip](https://github.com/myvoow/TouchTune/releases/latest/download/TouchTune.zip)，解压后把 TouchTune 拖到“应用程序”文件夹。
2. 打开 TouchTune。这个 App 没有经过 Apple 公证，所以第一次打开时会被 macOS 拦截。
3. 前往“系统设置”>“隐私与安全性”，点按“仍要打开”。

## 使用方法

轻点触控栏上的音符图标打开 TouchTune，然后在进度条上滑动手指就能调整播放进度。

点按屏幕顶部的音符图标可以打开设置，选择语言（法语、英语、中文或俄语）和进度条颜色，也可以让 TouchTune 从封面中取色。

已在 2017 款 13 英寸 MacBook Pro（macOS 26.7.5）上测试，还没在 macOS 15 上测过。Apple 芯片版本尚未测试。TouchTune 使用了 Apple 的私有函数，macOS 更新后可能会失效。

## 自行编译

需要 Xcode Command Line Tools 26 或更高版本（`xcode-select --install`）。

```bash
git clone https://github.com/myvoow/TouchTune.git
cd TouchTune
./build.sh && open TouchTune.app
```

## 致谢

感谢 [ungive](https://github.com/ungive) 开发的 [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter)，TouchTune 用它来读取和控制播放。
