[Français](README.md) | [English](README.en.md) | [简体中文](README.cn.md) | [Русский](README.ru.md)

# TouchTune

> If you're here, you'll probably be interested in [automix-intel](https://github.com/myvoow/automix-intel), which enables Apple Music's AutoMix on Intel Macs.

Apple Music on the Touch Bar: cover, title, progress and playback buttons.

![TouchTune during an AutoMix transition](docs/automix.gif)

When AutoMix blends two songs, a drop of Liquid Glass carries the next cover across the bar for as long as the mix lasts.

To know when a mix starts, TouchTune reads what Music writes in the macOS log. It doesn't modify Music and sends nothing over the Internet.

## Requirements

- MacBook Pro with a Touch Bar
- macOS 15 or later. The drop needs macOS 26 and an administrator account; without them, you get a simple fade.

## Installation

1. Download [TouchTune.zip](https://github.com/myvoow/TouchTune/releases/latest/download/TouchTune.zip), open it and drag TouchTune to Applications.
2. Open TouchTune. macOS blocks it the first time, because Apple has not checked the app.
3. Go to System Settings > Privacy & Security and click "Open Anyway".

## Usage

Touch the note in the Touch Bar to open TouchTune, then slide your finger along the bar to move through the song.

The note at the top of the screen opens the settings: the language (French, English, Chinese or Russian) and the bar color, which TouchTune can also take from the cover.

Tested on a 13-inch 2017 MacBook Pro with macOS 26.7.5, not on macOS 15 yet. The Apple silicon version has not been tried. TouchTune uses private Apple functions, so a macOS update may break it.

## Build it yourself

You need Xcode Command Line Tools 26 or later (`xcode-select --install`).

```bash
git clone https://github.com/myvoow/TouchTune.git
cd TouchTune
./build.sh && open TouchTune.app
```

## Thanks

Thanks to [ungive](https://github.com/ungive) for [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter), which reads and controls playback.
