<p align="center"><img src="icon/readme.png" width="128" alt="Displace icon"></p>

<h1 align="center">Displace</h1>

<p align="center">Tell macOS where your MacBook sits next to your monitor, in one click.</p>

<p align="center"><a href="media/displace.mp4"><img src="media/preview.gif" width="480" alt="Displace demo: the MacBook moves to the right, the mouse gets stuck, one click in the menu bar fixes it and the cursor crosses proportionally"></a><br><sub>Click to watch the video with sound.</sub></p>

---

Moved your MacBook to the other side of the desk? Instead of opening **System Settings → Displays → Arrange** every time, click the Displace icon in the menu bar and pick an arrow:

- ← Mac on the left
- → Mac on the right
- ↑ Mac above
- ↓ Mac below

The smaller display is centered on the larger one, and the display with the menu bar stays where it is.

### Proportional mouse

When the two displays have different sizes, macOS only lets the cursor cross where their edges overlap. With **Proportional mouse** on, the whole edge of one display maps to the whole edge of the other: the top corner of your monitor leads to the top corner of your MacBook.

## Install

```sh
brew install --cask manoeltelesps/tap/displace
```

Or download `Displace.zip` from [Releases](https://github.com/manoeltelesps/displace/releases), unzip it and move `Displace.app` to Applications.

> Displace is not notarized yet. If macOS says it can't verify the app, right-click it and choose **Open**, or run `xattr -dr com.apple.quarantine /Applications/Displace.app`. The Homebrew cask does this for you.

Requires macOS 13 or later, a MacBook and one external display.

## Build from source

```sh
git clone https://github.com/manoeltelesps/displace.git
cd displace
./build.sh            # builds, installs to ~/Applications and opens it
./build.sh --no-install
```

Everything is in `main.swift` (AppKit + CoreGraphics, no dependencies).

## License

MIT. The app icon is rendered from two CC BY 4.0 models: [MacBook Pro 14"](https://sketchfab.com/3d-models/macbook-pro-14-inch-cc4c925785e548a8ab54ff6aac781bc7) by DPM and [Apple Pro Display XDR](https://sketchfab.com/3d-models/apple-pro-display-xdr-d1df9f232006487c90be4adbf9e61bf4) by CG Asura.
