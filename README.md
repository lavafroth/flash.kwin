# flash.kwin

Like flash.nvim for windows in KDE. Jump to windows with a home row keypress.

> [!NOTE]  
> A substantial part of the scaffolding QML was assisted by Google Gemini as the QML docs
are incredibly sparse. The business logic is written by me. It may be useful to review the code regardless.

![a screenshot of the flash.kwin effect](./assets/screenshot.avif)

## Getting Started

```sh
git clone https://github.com/lavafroth/flash.kwin
kpackagetool6 --type KWin/Effect --install flash.kwin
```

In system settings

- Go to desktop effects
- Disable overview
- Enable flash.kwin

## Usage

- Press `super` `w` to see a grid of the active windows.
- Type the key sequence on the label to jump to a window.
