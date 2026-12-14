class Karuto < Formula
  desc "Screenshot, annotation, and screen recording utility for Wayland"
  homepage "https://github.com/rayhagimoto/karuto"
  url "https://codeload.github.com/rayhagimoto/karuto/tar.gz/bdc5f6701fa87156f4d6e1a9288e3f2bf1a19215"
  version "0.2.0"
  sha256 "851bd44a2f2da42bd8dff16753a84d65292440db91ef4f25ab61247c6b7ac6be"
  license "GPL-3.0-or-later"

  depends_on "imagemagick" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on :linux
  depends_on arch: :x86_64

  depends_on "cairo"
  depends_on "glib"
  depends_on "libxkbcommon"
  depends_on "pango"
  depends_on "vulkan-loader"
  depends_on "wayland"
  depends_on "wl-clipboard"

  deny_network_access!

  def fetch
    cd "linux" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    system "cargo", "build", "--release", "--locked", "--offline",
           "--manifest-path", "linux/Cargo.toml", "--target-dir", "target"
    bin.install "target/release/karuto"

    app_id = "local.karuto.app"
    desktop = Pathname("linux/#{app_id}.desktop")
    inreplace desktop, /^Exec=karuto /, "Exec=#{HOMEBREW_PREFIX}/bin/karuto "
    (share/"applications").install desktop
    [64, 128, 256].each do |size|
      icon_dir = share/"icons/hicolor/#{size}x#{size}/apps"
      icon_dir.mkpath
      system "magick", "assets/KarutoIcon-Dark.png", "-resize", "#{size}x#{size}", icon_dir/"#{app_id}.png"
      system "magick", "assets/KarutoIcon-Light.png", "-resize", "#{size}x#{size}", icon_dir/"#{app_id}-light.png"
    end
    pkgshare.install "LICENSE", "Resources/Licenses/Flameshot.txt", "Resources/Licenses/Flameshot-GPL-3.0.txt"
  end

  def caveats
    <<~EOS
      Capture requires a compatible Wayland compositor, such as Hyprland or Sway,
      as well as grim, xdg-utils, and a working Vulkan driver from your distribution.
      On Ubuntu, install grim and xdg-utils with apt.

      Run karuto capture to open the picker. For launcher discovery, your desktop
      session must include #{HOMEBREW_PREFIX}/share in XDG_DATA_DIRS.
    EOS
  end

  test do
    assert_equal "karuto #{version}", shell_output("#{bin}/karuto --version").strip
  end
end
