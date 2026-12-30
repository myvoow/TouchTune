[Français](README.md) | [English](README.en.md) | [简体中文](README.cn.md) | [Русский](README.ru.md)

# TouchTune

> Раз ты здесь, тебе, скорее всего, будет интересен и [automix-intel](https://github.com/myvoow/automix-intel): он включает AutoMix из Apple Music на Mac с Intel.

Apple Music на Touch Bar: обложка, название, прогресс и кнопки управления.

![TouchTune во время перехода AutoMix](docs/automix.gif)

Когда AutoMix сводит две песни, капля Liquid Glass проносит обложку следующей песни через всю полосу прогресса, пока длится переход.

Чтобы понять, когда начинается переход, TouchTune читает то, что приложение «Музыка» пишет в журнал macOS. Само приложение он не меняет и в интернет ничего не отправляет.

## Требования

- MacBook Pro с Touch Bar
- macOS 15 или новее. Для капли нужны macOS 26 и учётная запись администратора, иначе новая песня просто плавно сменит старую.

## Установка

1. Скачай [TouchTune.zip](https://github.com/myvoow/TouchTune/releases/latest/download/TouchTune.zip), распакуй и перетащи TouchTune в «Программы».
2. Открой TouchTune. В первый раз macOS его заблокирует, потому что приложение не проверено Apple.
3. Зайди в Системные настройки > Конфиденциальность и безопасность и нажми «Всё равно открыть».

## Использование

Коснись ноты на Touch Bar, чтобы открыть TouchTune, и проведи пальцем по полосе, чтобы перемотать песню.

Нота в строке меню открывает настройки: язык (французский, английский, китайский или русский) и цвет полосы, который TouchTune может брать и с обложки.

Проверено на 13-дюймовом MacBook Pro 2017 года с macOS 26.7.5, на macOS 15 пока нет. Версию для Apple Silicon пока никто не проверял. TouchTune использует закрытые функции Apple, поэтому обновление macOS может всё сломать.

## Собрать самому

Нужны Xcode Command Line Tools 26 или новее (`xcode-select --install`).

```bash
git clone https://github.com/myvoow/TouchTune.git
cd TouchTune
./build.sh && open TouchTune.app
```

## Благодарности

Спасибо [ungive](https://github.com/ungive) за [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter), который получает данные о воспроизведении и управляет им.
