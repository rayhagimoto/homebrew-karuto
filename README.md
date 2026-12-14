# Homebrew tap for Karuto

Karuto captures and annotates screenshots and records your screen. This tap builds Karuto from source on macOS and x86-64 Linux. Windows is not supported.

## macOS

This formula builds the macOS alpha, which targets macOS 15 or later. The build requires the macOS 27 SDK or newer. Xcode 27 requires Apple Silicon and macOS Tahoe 26.6 or later.

```sh
brew install --formula rayhagimoto/karuto/karuto
open "$(brew --prefix rayhagimoto/karuto/karuto)/libexec/Karuto.app"
```

Homebrew keeps the app bundle in its managed installation. The build is signed ad hoc, so macOS may ask for screen recording and accessibility permissions after an upgrade or rebuild. See [macOS setup](https://github.com/rayhagimoto/karuto#build-and-set-up-on-macos).

## Linux

Capture has been tested upstream on Hyprland and Sway. GNOME Wayland compatibility is unverified.

On Ubuntu, install the system helpers and make sure your graphics driver supports Vulkan. Then install Karuto with Homebrew:

```sh
sudo apt install grim xdg-utils
brew install --formula rayhagimoto/karuto/karuto
karuto --version
karuto configure --auto
karuto capture
```

Run shortcut setup from a terminal inside your Wayland desktop session. It is optional and configures Ctrl+Shift+4 on Hyprland or GNOME. Run `karuto update` for future upgrades.

For recording, install FFmpeg. For system audio and microphone capture, install the PulseAudio client tools. For OCR, install Tesseract and the language data you need. On Ubuntu these are available through apt as `ffmpeg`, `pulseaudio-utils`, and `tesseract-ocr`.

If the launcher does not appear, add `$(brew --prefix)/share` to your desktop session's `XDG_DATA_DIRS` while preserving its existing entries. You can also open Karuto directly with `karuto capture`.
