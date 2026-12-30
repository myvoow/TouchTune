[Français](README.md) | [English](README.en.md) | [简体中文](README.cn.md) | [Русский](README.ru.md)

# TouchTune

> Si tu es ici, tu seras probablement intéressé par [automix-intel](https://github.com/myvoow/automix-intel), pour activer AutoMix d'Apple Music sur Mac Intel.

Apple Music sur la Touch Bar : pochette, titre, progression et boutons de lecture.

![TouchTune pendant un mélange AutoMix](docs/automix.gif)

Quand AutoMix mélange deux morceaux, une goutte de Liquid Glass fait traverser la barre à la pochette suivante, le temps du mélange.

Pour savoir quand un mélange commence, TouchTune lit ce que Musique écrit dans le journal de macOS. Il ne modifie pas Musique et n'envoie rien sur Internet.

## Il faut

- MacBook Pro avec Touch Bar
- macOS 15 ou plus. La goutte demande macOS 26 et un compte administrateur ; sinon, c'est un simple fondu.

## Installation

1. Télécharge [TouchTune.zip](https://github.com/myvoow/TouchTune/releases/latest/download/TouchTune.zip), ouvre-le et glisse TouchTune dans Applications.
2. Ouvre TouchTune. macOS le bloque la première fois, car l'app n'est pas validée par Apple.
3. Va dans Réglages Système > Confidentialité et sécurité, puis clique sur « Ouvrir quand même ».

## Utilisation

Touche la note dans la Touch Bar pour ouvrir TouchTune, puis glisse le doigt sur la barre pour avancer dans le morceau.

La note en haut de l'écran ouvre les réglages : la langue (français, anglais, chinois ou russe) et la couleur de la barre, que TouchTune peut aussi tirer de la pochette.

Testé sur un MacBook Pro 13 pouces 2017 avec macOS 26.7.5, pas encore sur macOS 15. La version Apple Silicon n'a pas été essayée. TouchTune utilise des fonctions privées d'Apple : une mise à jour de macOS peut le casser.

## Compiler toi-même

Il faut les Xcode Command Line Tools 26 ou plus (`xcode-select --install`).

```bash
git clone https://github.com/myvoow/TouchTune.git
cd TouchTune
./build.sh && open TouchTune.app
```

## Merci

Merci à [ungive](https://github.com/ungive) pour [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter), qui lit et commande la lecture.
