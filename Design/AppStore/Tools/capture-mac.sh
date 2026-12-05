#!/bin/zsh
# Takes the raw Mac screenshots in German and English (dark mode, 1280 × 800 pt window).
# Run from the project folder after building the FavoriteRecipes scheme for Mac Catalyst (Debug).
# Needs Screen Recording access for the app that runs this script.
APP=${1:?path to the built FavoriteRecipes.app}
OUT=$PWD/Design/AppStore/Raw
TOOLS=$PWD/Design/AppStore/Tools
swiftc -O $TOOLS/winid.swift -o /tmp/favoriterecipes-winid
for lang in de en; do
  locale=$([ $lang = de ] && echo de_DE || echo en_US)
  mkdir -p $OUT/$lang
  n=0
  for screen in recipes reading cooking shopping; do
    n=$((n+1))
    pkill -x FavoriteRecipes; sleep 1
    extra=(); [ $screen != recipes ] && extra=(-ui-showcase-screen $screen)
    open -n "$APP" --args -ui-testing -ui-showcase $extra -AppleLanguages "($lang)" -AppleLocale $locale \
      -AppleInterfaceStyle Dark -ApplePersistenceIgnoreState YES
    sleep 8
    screencapture -o -x -l $(/tmp/favoriterecipes-winid) $OUT/$lang/mac_0${n}_$screen.png
  done
  pkill -x FavoriteRecipes
done
