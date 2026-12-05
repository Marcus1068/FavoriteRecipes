#!/bin/zsh
# Takes the raw iPhone, iPad and iPhone Duo screenshots in every language (dark mode).
# LANGS="es it fr" limits the languages.
# Run from the project folder. Simulator ids are from this Mac; adjust them if needed.
# The iPhone Duo must be closed (466 × 678 pt screen).
set -e
OUT=$PWD/Design/AppStore/Raw
LANGS=(${=LANGS:-de en es it fr})
for spec in "iphone:B0AECCD9-B414-4A3D-8333-B1C153D524D2" "ipad:5846ED14-DCB4-4004-A49E-401DD9DF40E0" "duo:4FC7E565-5DAA-4EEB-B7E8-6DDD7E22CCAC"; do
  dev=${spec%%:*}; U=${spec#*:}
  xcrun simctl boot $U 2>/dev/null || true; xcrun simctl bootstatus $U -b >/dev/null
  xcrun simctl ui $U appearance dark
  xcrun simctl status_bar $U override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 --dataNetwork wifi
  xcrun simctl spawn $U defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true
  for lang in $LANGS; do
    TEST_RUNNER_SHOT_DIR=$OUT TEST_RUNNER_SHOT_LANG=$lang TEST_RUNNER_SHOT_DEVICE=$dev xcodebuild -project FavoriteRecipes.xcodeproj \
      -scheme FavoriteRecipesUITests -destination "id=$U" test -only-testing:FavoriteRecipesUITests/AppStoreScreenshotsUITests -quiet
  done
done
