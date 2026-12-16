#!/bin/zsh
# Builds Displace.app (universal), installs it to ~/Applications and makes build/Displace.zip
set -e
cd "${0:A:h}"
VERSION=${VERSION:-1.0.0}
APP=build/Displace.app
rm -rf build && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/AppIcon.iconset
for s in 16 32 128 256 512; do
  sips -z $s $s icon/app.png --out build/AppIcon.iconset/icon_${s}x${s}.png >/dev/null
  sips -z $((s*2)) $((s*2)) icon/app.png --out build/AppIcon.iconset/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
swiftc -O -target arm64-apple-macos13 main.swift -o build/Displace-arm64
swiftc -O -target x86_64-apple-macos13 main.swift -o build/Displace-x86_64
lipo -create build/Displace-arm64 build/Displace-x86_64 -output "$APP/Contents/MacOS/Displace"
cat > "$APP/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Displace</string>
<key>CFBundleDisplayName</key><string>Displace</string>
<key>CFBundleIdentifier</key><string>com.manoeltelesps.displace</string>
<key>CFBundleExecutable</key><string>Displace</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>pt-BR</string></array>
<key>LSUIElement</key><true/>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHumanReadableCopyright</key><string>MIT License</string>
</dict></plist>
P
codesign --force -s - "$APP"
(cd build && ditto -c -k --keepParent Displace.app Displace.zip)
if [[ "$1" != "--no-install" ]]; then
  pkill -x Displace || true
  rm -rf ~/Applications/Displace.app && cp -R "$APP" ~/Applications/
  open ~/Applications/Displace.app
fi
echo "ok $(shasum -a 256 build/Displace.zip | cut -d' ' -f1)"
