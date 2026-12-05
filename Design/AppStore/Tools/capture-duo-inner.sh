#!/bin/zsh
# Takes the raw screenshots for the iPhone Duo's inner display (open, landscape 2853 × 2007).
# UI tests only capture the outer display, so this launches the app (already installed by
# capture-simulators.sh) with the showcase arguments and captures display 3 with simctl.
# Open the Duo first (posture "open"). The context menu shot needs a long press and is taken
# by hand: long-press the front card, then run
#   xcrun simctl io <id> screenshot --display=3 Design/AppStore/Raw/<lang>/duoinner_05_contextMenu.png
set -e
U=${1:-4FC7E565-5DAA-4EEB-B7E8-6DDD7E22CCAC}
OUT=$PWD/Design/AppStore/Raw
typeset -A LOCALE=(de de_DE en en_US es es_ES it it_IT fr fr_FR)
LANGS=(${=LANGS:-de en es it fr})
xcrun simctl ui $U appearance dark
xcrun simctl status_bar $U override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 --dataNetwork wifi
for lang in $LANGS; do
  locale=$LOCALE[$lang]
  mkdir -p "$OUT/$lang"
  n=1
  for screen in recipes reading cooking shopping; do
    extra=()
    [[ $screen != recipes ]] && extra=(-ui-showcase-screen $screen)
    xcrun simctl launch --terminate-running-process $U de.marcus-deuss.FavoriteRecipes \
      -ui-testing -ui-showcase -AppleLanguages "($lang)" -AppleLocale $locale $extra >/dev/null
    sleep 9   # let the "added to shopping list" banner disappear
    xcrun simctl io $U screenshot --display=3 "$OUT/$lang/duoinner_0${n}_$screen.png" >/dev/null 2>&1
    n=$((n + 1))
  done
done
