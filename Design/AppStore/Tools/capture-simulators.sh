#!/bin/zsh
# Takes the raw iPhone, iPad and iPhone Duo screenshots in every language (dark mode).
# LANGS="es it fr" limits the languages, DEVICES="ipad" the devices.
# Run from the project folder. Simulator ids are from this Mac; adjust them if needed.
# The iPhone Duo must be closed (466 × 678 pt screen).
#
# The status bar shows the date in the simulator's system language (on iPad), so each
# language switches the simulator to it and restarts it. The original language is restored
# at the end, also when the script stops early.
set -e
OUT=$PWD/Design/AppStore/Raw
LANGS=(${=LANGS:-de en es it fr})
DEVICES=(${=DEVICES:-iphone ipad duo})
typeset -A IDS=(iphone B0AECCD9-B414-4A3D-8333-B1C153D524D2 ipad 5846ED14-DCB4-4004-A49E-401DD9DF40E0 duo 4FC7E565-5DAA-4EEB-B7E8-6DDD7E22CCAC)
typeset -A LOCALE=(de de_DE en en_US es es_ES it it_IT fr fr_FR)

# Switches the simulator's system language and restarts it so the status bar picks it up.
set_system_language() { # <udid> <AppleLanguages…> -- <AppleLocale>
  local U=$1; shift
  local langs=(); while [[ $1 != -- ]]; do langs+=$1; shift; done; shift
  xcrun simctl spawn $U defaults write -g AppleLanguages -array $langs
  xcrun simctl spawn $U defaults write -g AppleLocale $1
  xcrun simctl shutdown $U 2>/dev/null || true
  xcrun simctl boot $U; xcrun simctl bootstatus $U -b >/dev/null
  xcrun simctl ui $U appearance dark
  xcrun simctl status_bar $U override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 --dataNetwork wifi
}

for dev in $DEVICES; do
  U=$IDS[$dev]
  xcrun simctl boot $U 2>/dev/null || true; xcrun simctl bootstatus $U -b >/dev/null
  original_langs=($(xcrun simctl spawn $U defaults read -g AppleLanguages | tr -d '(),"'))
  original_locale=$(xcrun simctl spawn $U defaults read -g AppleLocale)
  trap "set_system_language $U $original_langs -- $original_locale" EXIT
  xcrun simctl spawn $U defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true
  for lang in $LANGS; do
    set_system_language $U $lang -- $LOCALE[$lang]
    TEST_RUNNER_SHOT_DIR=$OUT TEST_RUNNER_SHOT_LANG=$lang TEST_RUNNER_SHOT_DEVICE=$dev xcodebuild -project FavoriteRecipes.xcodeproj \
      -scheme FavoriteRecipesUITests -destination "id=$U" test -only-testing:FavoriteRecipesUITests/AppStoreScreenshotsUITests -quiet
  done
  set_system_language $U $original_langs -- $original_locale
  trap - EXIT
done
