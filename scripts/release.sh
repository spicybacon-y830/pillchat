#!/bin/bash
# Prépare build/PillChat.dmg à joindre à une release GitHub :
# on l'ouvre et on glisse PillChat dans Applications, comme n'importe quelle app.
# Signature ad hoc (pas de certificat local) : la même app pour tout le monde.
set -euo pipefail
cd "$(dirname "$0")/.."

NO_DEV_CERT=1 ./scripts/build.sh

# Avec un certificat « Developer ID Application » (compte Apple Developer payant), l'app est signée
# pour Apple puis notariée : macOS l'ouvre alors directement, sans « Ouvrir quand même ».
# Le profil de notarisation se crée une fois :
#   xcrun notarytool store-credentials PillChat --apple-id <ton Apple ID> --team-id <équipe>
DEVID=$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application:[^"]*\)".*/\1/p' | head -1)
if [ -n "$DEVID" ]; then
    codesign --force --options runtime --timestamp --entitlements scripts/release.entitlements \
        --sign "$DEVID" --identifier app.pillchat.PillChat build/PillChat.app
    echo "🔏 signée avec $DEVID"
fi

NAME="PillChat"
DMG="build/$NAME.dmg"
RW="build/$NAME-rw.dmg"
STAGE="build/dmg"
rm -rf "$STAGE" "$DMG" "$RW"
mkdir -p "$STAGE/.background"
cp -R "build/$NAME.app" "$STAGE/"
ln -s /Applications "$STAGE/Applications"

# Fond avec la flèche (1x + 2x pour les écrans Retina).
swift scripts/dmg-background.swift build/bg.png 1
swift scripts/dmg-background.swift build/bg@2x.png 2
tiffutil -cathidpicheck build/bg.png build/bg@2x.png -out "$STAGE/.background/background.tiff" >/dev/null 2>&1

hdiutil create -quiet -volname "$NAME" -srcfolder "$STAGE" -fs HFS+ -format UDRW -ov "$RW"
DEV=$(hdiutil attach -readwrite -noverify -noautoopen "$RW" | awk '/Apple_HFS/ {print $1}')
MOUNT="/Volumes/$NAME"

# Mise en page de la fenêtre (taille, icônes, fond) par le Finder.
osascript <<OSA || echo "⚠️ mise en page Finder ignorée"
tell application "Finder"
    tell disk "$NAME"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set the bounds of container window to {200, 120, 800, 520}
        set opts to the icon view options of container window
        set arrangement of opts to not arranged
        set icon size of opts to 112
        set text size of opts to 13
        set background picture of opts to file ".background:background.tiff"
        set position of item "$NAME.app" of container window to {160, 190}
        set position of item "Applications" of container window to {440, 190}
        update without registering applications
        delay 1
        close
    end tell
end tell
OSA

sync
hdiutil detach -quiet "$DEV" || hdiutil detach -force -quiet "$DEV"
hdiutil convert -quiet "$RW" -format UDZO -imagekey zlib-level=9 -o "$DMG"
rm -rf "$RW" "$STAGE" build/bg.png build/bg@2x.png

if [ -n "$DEVID" ]; then
    codesign --sign "$DEVID" --timestamp "$DMG"
    xcrun notarytool submit "$DMG" --keychain-profile PillChat --wait
    xcrun stapler staple "$DMG"
    echo "✅ notariée par Apple"
fi
echo "📦 $DMG"
