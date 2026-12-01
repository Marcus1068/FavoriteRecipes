# FavoriteRecipes

A recipe app for **iPhone**, **iPad** and **Mac** (Mac Catalyst), built with SwiftUI and SwiftData and synced through iCloud. Available in English and German.

---

## Features

### Collecting recipes

| Feature | Details |
|---|---|
| **Web import** | Paste a link (or send it from Safari via the share extension or a Shortcut); ingredients, steps, times and servings are read from the page's schema.org recipe data |
| **Scan** | Photograph a cookbook page or add a PDF; the text is read on the device (Vision, PDFKit) |
| **Apple Intelligence** | On supported devices, scanned text is sorted into ingredients and steps, and corrections and a category are suggested — all on the device |
| **Recipe files** | Share a recipe as a `.favoriterecipe` file (AirDrop, Messages, Mail) and open it in the app to add it |
| **Photos** | Pick from the photo library or take a picture; images are compressed to at most 1 MB |

### Browsing

| Feature | Details |
|---|---|
| **3D carousel** | Swipe through recipe cards; tap a card to read the whole recipe |
| **Reading view** | Photo, rating, tags, servings, times, ingredients, numbered steps, notes, source and cooking history |
| **Search, filter, sort** | Search names, ingredients, notes and tags; filter by category, rating and tag; sort by date, name, rating or last cooked |
| **Categories** | Meat · Noodles · Fish · Vegetarian · Vegan · Cake · Cookies · Soup · Drinks |
| **Favorites** | Shown in their own strip above the carousel |
| **Inspire Me** | Picks a random recipe |

### Cooking and shopping

| Feature | Details |
|---|---|
| **Cooking mode** | Tick off ingredients and follow the steps one at a time; the screen stays awake |
| **Servings and units** | Scale amounts to any number of servings and convert between metric and imperial units |
| **Timers** | Times in a step (“simmer for 10 minutes”) become timers, with notifications and a Live Activity on the Lock Screen and in the Dynamic Island |
| **Cooking history** | Log when a recipe was cooked, with a note |
| **Shopping list** | Collects the ingredients of several recipes, adds up amounts, and can be shared or sent to Reminders |

### System integration

| Feature | Details |
|---|---|
| **iCloud sync** | SwiftData with CloudKit; falls back to local storage when iCloud is not available |
| **Siri and Shortcuts** | “Inspire me”, “Open recipe” and “Import recipe from link” |
| **Spotlight** | Recipes can be found and opened from system search |
| **Mac and iPad** | Keyboard shortcuts (⌘N new recipe, ⌘I import, arrow keys in the carousel and cooking mode); on the Mac the window keeps its size and position |
| **Accessibility** | VoiceOver labels and actions, Dynamic Type (a list replaces the cards at the largest sizes), Reduce Motion, sufficient contrast, 44 pt touch targets |
| **Undo** | Deleted recipes can be restored from a banner |

---

## Requirements

| | Minimum |
|---|---|
| iOS / iPadOS | 26.2 |
| macOS (Mac Catalyst) | 26.2 |
| Xcode | 26.2 |

Apple Intelligence features need a device that supports it; the rest of the app works without it.

---

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/Marcus1068/FavoriteRecipes.git
   cd FavoriteRecipes
   ```

2. Open **FavoriteRecipes.xcodeproj** in Xcode.

3. Select a device or simulator and press **⌘R**.

> **iCloud sync** needs a signing team with the iCloud (CloudKit) capability. Without it, the app falls back to on-device storage.

### Building and testing from the command line

```bash
xcodebuild -project FavoriteRecipes.xcodeproj -scheme FavoriteRecipes \
  -destination 'platform=iOS Simulator,name=iPhone 17' build

# Unit tests (Swift Testing)
xcodebuild -project FavoriteRecipes.xcodeproj -scheme FavoriteRecipes \
  -destination 'platform=iOS Simulator,name=iPhone 17' test -only-testing:FavoriteRecipesTests

# UI tests (XCTest)
xcodebuild -project FavoriteRecipes.xcodeproj -scheme FavoriteRecipesUITests \
  -destination 'platform=iOS Simulator,name=iPhone 17' test

swiftlint   # configuration in .swiftlint.yml
```

UI tests launch the app with `-ui-testing`, which uses an in-memory store with three sample recipes (see `Utilities/UITestSupport.swift`).

---

## Project Structure

```
FavoriteRecipes/                 App target
├── FavoriteRecipesApp.swift     Model container and app-wide state
├── ContentView.swift            Tabs: Recipes, Shopping, Options, About
├── Models/                      Recipe (@Model) and its extensions, categories, filter, sort
├── Views/                       Recipes screen, carousel, cards, reading view, editor
├── Import/                      Web import (schema.org JSON-LD)
├── Exchange/                    .favoriterecipe file format
├── Ingredients/                 Ingredient parsing, units, scaling and conversion
├── Cooking/                     Cooking mode, step timers, TimerCenter
├── Shopping/                    Shopping list and Reminders export
├── Assistant/                   On-device Apple Intelligence (Foundation Models)
├── AppIntents/                  Siri, Shortcuts and Spotlight
├── Navigation/                  AppNavigation: single entry point for links, shortcuts and intents
├── Onboarding/                  First-launch introduction
├── Undo/                        Undo for deleted recipes
├── Utilities/                   Model container setup, OCR, images, Mac windows, test support
├── Localizable.xcstrings        UI strings (symbol keys, English and German)
├── InfoPlist.xcstrings          Permission texts and names
└── AppShortcuts.xcstrings       Siri phrases
FavoriteRecipesShare/            Share extension: sends links from other apps to the web import
FavoriteRecipesWidgets/          Live Activity for running timers
Shared/                          TimerActivityAttributes, used by the app and the widget
FavoriteRecipesTests/            Unit tests
FavoriteRecipesUITests/          UI tests, including accessibility audits
```

---

## Architecture

- **SwiftData** with a single `@Model`, `Recipe`, synced through the CloudKit container `iCloud.de.marcus-deuss.FavoriteRecipes`. Because of CloudKit, all model properties have defaults or are optional.
- **Observable state**: app-wide models (`AppNavigation`, `ShoppingStore`, `TimerCenter`, `UndoDeleteModel`) are `@Observable` classes injected through the environment.
- **Concurrency**: main-actor default isolation with approachable concurrency.
- **Localization** through string catalogs with symbol keys, e.g. `Text(.myRecipes)`.
- **No third-party dependencies**: SwiftUI and Apple frameworks only.

---

## License

Licensed under the **Apache License, Version 2.0** — see [LICENSE.md](LICENSE.md) for details.
