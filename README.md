# flash.kwin

Like flash.nvim for windows in KDE. Jump to windows with a home row keypress.

> [!NOTE]  
> Over 75% of this is vibe-coded with Google Gemini because I found the QML,
specifically org.kde.KWin documentation incredibly sparse. Review the code
yourself before use.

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
