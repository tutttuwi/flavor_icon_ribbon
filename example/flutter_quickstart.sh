#!/usr/bin/env bash
set -euo pipefail

package_root="$(cd "$(dirname "$0")/.." && pwd)"
demo="$(mktemp -d)/ribbon_demo"
flutter create --platforms=android --no-pub "$demo"
cd "$demo"
flutter pub add "dev:flavor_icon_ribbon:{path: '$package_root'}"

resources=android/app/src
mkdir -p assets/img
cp "$resources/main/res/mipmap-xxxhdpi/ic_launcher.png" assets/img/icon.png
# Use the same labels and colors as the two-platform example.
sed 's/^platforms: .*/platforms: [android]/' \
  "$package_root/example/flavor_icon_ribbon.yaml" > flavor_icon_ribbon.yaml
for flavor in dev stg prod; do
  for density in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
    target="$resources/$flavor/res/mipmap-$density"
    mkdir -p "$target"
    cp "$resources/main/res/mipmap-$density/ic_launcher.png" "$target/"
  done
done

dart run flavor_icon_ribbon
dart run flavor_icon_ribbon --check
for flavor in dev stg prod; do
  echo "$demo/$resources/$flavor/res/mipmap-xxxhdpi/ic_launcher.png"
done
