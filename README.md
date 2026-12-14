# Homebrew tap for Karuto

Karuto captures and annotates screenshots and records your screen. This tap currently packages the Linux release for x86-64. Capture has been tested upstream on Hyprland and Sway. GNOME Wayland compatibility is unverified.

On Ubuntu, install the system helpers and make sure your graphics driver supports Vulkan. Then install Karuto with Homebrew:

```sh
sudo apt install grim xdg-utils
brew install --formula rayhagimoto/karuto/karuto
karuto --version
karuto capture
```

For recording, install FFmpeg. For system audio and microphone capture, install the PulseAudio client tools. For OCR, install Tesseract and the language data you need. On Ubuntu these are available through apt as `ffmpeg`, `pulseaudio-utils`, and `tesseract-ocr`.

If the launcher does not appear, add `$(brew --prefix)/share` to your desktop session's `XDG_DATA_DIRS` while preserving its existing entries. You can also open Karuto directly with `karuto capture`.

The macOS cask will follow once a signed, notarized app archive is available. For now, see the [macOS source build instructions](https://github.com/rayhagimoto/karuto#build-and-set-up-on-macos). Windows is not supported.
