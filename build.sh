#!/bin/sh
# ./build.sh            builds for this Mac
# ./build.sh universal  builds for Intel and Apple Silicon
set -eu
cd "$(dirname "$0")"

ARCHS=$(uname -m)
[ "${1:-}" = universal ] && ARCHS="x86_64 arm64"
APP=TouchTune.app
RES=$APP/Contents/Resources
V=Vendor/mediaremote-adapter

BINS= FLAGS=
for arch in $ARCHS; do
  swift build -c release --product TouchTune --triple "$arch-apple-macosx15.0"
  BINS="$BINS .build/$arch-apple-macosx/release/TouchTune"
  FLAGS="$FLAGS -arch $arch"
done

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$RES/MediaRemoteAdapter.framework"
lipo -create $BINS -output "$APP/Contents/MacOS/TouchTune"
cp Info.plist "$APP/Contents/"
cp Icon/AppIcon.icns "$RES/"
cp "$V/bin/mediaremote-adapter.pl" "$RES/"
cp "$V/LICENSE" "$RES/mediaremote-adapter-LICENSE"

clang -dynamiclib -fobjc-arc -fvisibility=default $FLAGS -mmacosx-version-min=15.0 -w \
  -I"$V/include" -I"$V/src" "$V"/src/adapter/*.m "$V"/src/private/*.m "$V"/src/utility/*.m \
  -framework Foundation -framework AppKit -framework UniformTypeIdentifiers \
  -install_name @rpath/MediaRemoteAdapter.framework/MediaRemoteAdapter \
  -o "$RES/MediaRemoteAdapter.framework/MediaRemoteAdapter"

cp NextSong/next-song.pl "$RES/"
clang -dynamiclib -fobjc-arc $FLAGS -mmacosx-version-min=15.0 -framework Foundation NextSong/NextSong.m -o "$RES/NextSong.dylib"

codesign --force -s - "$RES/NextSong.dylib"
codesign --force -s - "$RES/MediaRemoteAdapter.framework/MediaRemoteAdapter"
codesign --force -s - "$APP"
echo "Built $APP"
