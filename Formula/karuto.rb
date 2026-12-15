class Karuto < Formula
  desc "Screenshot, annotation, and screen recording utility"
  homepage "https://github.com/rayhagimoto/karuto"
  license "GPL-3.0-or-later"

  depends_on "rust" => :build

  on_macos do
    url "https://codeload.github.com/rayhagimoto/karuto/tar.gz/86fa98c1b96f92bdf26fe6d3cdbaa312e03592ee"
    version "0.3.0-alpha.1"
    sha256 "2c3d8a9ff2493f5741a5aedab5da8b9d535b40905124018f982ff78488af995c"

    depends_on "librsvg" => :build
    depends_on macos: :sequoia
  end

  on_linux do
    url "https://codeload.github.com/rayhagimoto/karuto/tar.gz/c1ba970ab3abb3035c4df8ef6b98b1f47836d75a"
    version "0.2.4"
    sha256 "8e139d9c1010c383df72517b006a5c5cb027d3bbef32e5a9d37a0c0401022e28"

    depends_on "imagemagick" => :build
    depends_on "pkgconf" => :build
    depends_on arch: :x86_64

    depends_on "cairo"
    depends_on "glib"
    depends_on "libxkbcommon"
    depends_on "pango"
    depends_on "vulkan-loader"
    depends_on "wayland"
    depends_on "wl-clipboard"
  end

  deny_network_access!

  def fetch
    cd(OS.mac? ? "stitcher" : "linux") do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    if OS.mac?
      install_macos
    else
      install_linux
    end
  end

  def install_macos
    sdk_version = Utils.safe_popen_read("xcrun", "--sdk", "macosx", "--show-sdk-version").strip
    if Version.new(sdk_version) < Version.new("27")
      odie "Karuto requires the macOS 27 SDK. Select Xcode or Command Line Tools with that SDK or newer."
    end

    ENV["KARUTO_SIGN_IDENTITY"] = "-"
    system "bash", "scripts/build.sh"
    libexec.install "dist/Karuto.app"
  end

  def install_linux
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
    if OS.mac?
      return <<~EOS
        To open Karuto:
          open "#{opt_libexec}/Karuto.app"

        The app is signed ad hoc. After rebuilding or upgrading, macOS may ask you
        to grant screen recording and accessibility permissions again.
      EOS
    end

    <<~EOS
      Capture requires a compatible Wayland compositor, such as Hyprland or Sway,
      as well as grim, xdg-utils, and a working Vulkan driver from your distribution.
      On Ubuntu, install grim and xdg-utils with apt.

      Run karuto capture to open the picker. On Hyprland or GNOME Wayland, run
      karuto configure --auto from your desktop session to set up Ctrl+Shift+4.
      Run karuto update for future upgrades. For launcher discovery, your desktop
      session must include #{HOMEBREW_PREFIX}/share in XDG_DATA_DIRS.
    EOS
  end

  test do
    if OS.mac?
      app = libexec/"Karuto.app"
      assert_predicate app/"Contents/MacOS/Karuto", :executable?
      system "codesign", "--verify", "--strict", app
    else
      assert_equal "karuto #{version}", shell_output("#{bin}/karuto --version").strip
    end
  end
end
