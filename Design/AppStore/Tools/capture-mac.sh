#!/bin/zsh
# Takes the raw Mac screenshots in every language (dark mode, 1280 × 800 pt window).
# LANGS="es it fr" limits the languages.
# Run from the project folder after building the FavoriteRecipes scheme for Mac Catalyst (Debug).
# Needs Screen Recording access for the app that runs this script.
APP=${1:?path to the built FavoriteRecipes.app}
OUT=$PWD/Design/AppStore/Raw
typeset -A LOCALE=(de de_DE en en_US es es_ES it it_IT fr fr_FR)
LANGS=(${=LANGS:-de en es it fr})
TOOLS=$PWD/Design/AppStore/Tools
swiftc -O $TOOLS/winid.swift -o /tmp/favoriterecipes-winid
for lang in $LANGS; do
  locale=$LOCALE[$lang]
  mkdir -p $OUT/$lang
  n=0
  for screen in recipes reading cooking shopping grid; do
    n=$((n+1))
    pkill -x FavoriteRecipes; sleep 1
    extra=(); window=()
    case $screen in
      recipes) ;;
      # The recipes page in the grid layout.
      grid) extra=(-recipeLayout grid) ;;
      # Cooking mode opens in its own window (1000 pt wide) beside the recipe.
      cooking) extra=(-ui-showcase-screen cooking); window=(1000) ;;
      *) extra=(-ui-showcase-screen $screen) ;;
    esac
    open -n "$APP" --args -ui-testing -ui-showcase $extra -AppleLanguages "($lang)" -AppleLocale $locale \
      -AppleInterfaceStyle Dark -ApplePersistenceIgnoreState YES
    sleep 8
    screencapture -o -x -l $(/tmp/favoriterecipes-winid $window) $OUT/$lang/mac_0${n}_$screen.png
  done
  pkill -x FavoriteRecipes
done
