# FavoriteRecipes

**English** · [Deutsch](README.de.md)

FavoriteRecipes is a personal cookbook for **iPhone**, **iPad** and **Mac** (Mac Catalyst). It collects recipes from websites, cookbook pages, PDFs and friends, shows them as photo cards, and helps while you cook and shop. Recipes sync through iCloud, and everything that reads or rewrites a recipe runs on the device.

The app is available in **English, German, Spanish, Italian and French**. It is built only with SwiftUI, SwiftData and other Apple frameworks, with no third-party dependencies.

---

## Contents

- [The app at a glance](#the-app-at-a-glance)
- [Collecting recipes](#collecting-recipes)
- [Browsing your recipes](#browsing-your-recipes)
- [Editing a recipe](#editing-a-recipe)
- [Cooking](#cooking)
- [What Can I Cook?](#what-can-i-cook)
- [Shopping](#shopping)
- [Widgets](#widgets)
- [Options and statistics](#options-and-statistics)
- [Siri, Shortcuts and Spotlight](#siri-shortcuts-and-spotlight)
- [iPad and Mac](#ipad-and-mac)
- [Accessibility](#accessibility)
- [Privacy](#privacy)
- [Requirements](#requirements)
- [Getting started](#getting-started)
- [Project structure](#project-structure)
- [Architecture](#architecture)
- [License](#license)

---

## The app at a glance

The app has four tabs:

| Tab | What it does |
|---|---|
| **Recipes** | Your collection as swipeable photo cards, with favorites, search, filters and sorting |
| **Shopping** | A shopping list built from the recipes you pick |
| **Options** | Inspire Me settings, the introduction, statistics and data management |
| **About** | Version and a short description of the app |

On first launch, a short introduction presents the main features, including What Can I Cook?, shopping by aisle and the widgets. You can show it again at any time from Options.

---

## Collecting recipes

### Import from the web
Paste the link to a recipe page, and the app reads the recipe data the page provides (schema.org JSON-LD). It fills in the name, photo, ingredients, steps, preparation and cooking times, servings and source. It also guesses a category and removes suffixes such as "– Recipe" or "Rezept" from the title.

You can also send a page to the app without copying the link:
- from Safari or any other app, through the **share extension**;
- with the **"Import recipe from link"** Shortcut or Siri.

### Scan cookbook pages and PDFs
Photograph a page from a cookbook or a handwritten note, or add a PDF. The text is read on the device with Vision and PDFKit. The original photo or PDF stays with the recipe, so you can always look at the source.

### Apple Intelligence
On devices that support Apple Intelligence, the app tidies up scanned text with the on-device Foundation Models:
- it separates ingredients from steps;
- it suggests corrections, a title and a category;
- you review every proposed change before it is applied.

Nothing is sent to a server. On devices without Apple Intelligence, the rest of the app works unchanged.

### Recipe files
Share a recipe as a `.favoriterecipe` file through AirDrop, Messages or Mail. Opening such a file adds the recipe, including its photo, to your collection.

### Writing your own
Add a recipe by hand with a photo from the library or the camera. Photos are compressed to at most 1 MB so the library stays small and syncs quickly.

---

## Browsing your recipes

### Card carousel
Recipes appear as large photo cards in a 3D carousel. Each card shows the photo, name, category, rating and a favorite badge, along with a Share button. Swipe to move between cards. Tap a card to open the reading view; tap a neighbouring card that peeks out to move to it.

Long-press a card for a menu with a preview:
- a row of quick actions: favorite, cooking mode and edit;
- add to the shopping list and duplicate;
- delete, which you can undo from a banner.

### Reading view
The reading view shows the whole recipe on one screen:
- photo, rating, category and tags;
- servings and preparation, cooking and total time;
- ingredients, plus the scanned photo or PDF of the original;
- numbered steps and notes;
- source link and cooking history.

From here you can start cooking mode, edit the recipe, mark it as a favorite, add it to the shopping list or share it.

### Favorites
Favorite recipes appear in their own strip above the carousel, so they are always one tap away.

### Search, filter and sort
- **Search** looks through names, ingredients, notes and tags.
- **Filter** by category, minimum rating and tag.
- **Sort** by newest, oldest, name, rating or last cooked.

Categories: Meat · Noodles · Fish · Vegetarian · Vegan · Salad · Soup · Bread · Breakfast · Cake · Cookies · Desserts · Drinks.

### Inspire Me
Can't decide? **Inspire Me** picks a random recipe. It also works with a single recipe or when you only have favorites. In Options you can choose whether favorites are included.

---

## Editing a recipe

The editor covers everything a recipe can hold:
- name, photo, category, rating and tags;
- servings and times;
- ingredients as text, as a photo or as a PDF;
- steps, notes and the source link;
- cooking history.

Recipes can be duplicated as a starting point for a variation. Deleted recipes can be restored from the undo banner.

---

## Cooking

### Cooking mode
Cooking mode shows one step at a time in large type, with the ingredients on a separate tab. Tick off ingredients as you go. The screen stays awake while cooking mode is open.

### Servings and units
Ingredients are parsed into amount, unit and name. That lets the app:
- scale amounts to any number of servings;
- convert between metric and imperial units, or keep the recipe's original units.

### Step timers
Times mentioned in a step ("simmer for 10 minutes") become timer buttons. Several timers can run at once. When a timer ends, you get a notification. While timers run, a **Live Activity** shows them on the Lock Screen and in the Dynamic Island.

### Cooking history
After cooking, log the date with a note, such as "less salt next time". The history appears in the reading view, and you can sort the collection by when you last cooked each recipe.

---

## What Can I Cook?

Tap the fridge button in the Recipes toolbar to open **What Can I Cook?**:
- Under **At Home**, list what you have: type ingredients (several at once, separated by commas) or use **Add from Photo** (food recognition with Apple Intelligence on the device, iOS 27). The list is kept for next time.
- The app shows your own recipes that use these ingredients, those with the fewest missing ingredients first: "Still needed: burrata and basil" or "You have everything".
- Salt, pepper, oil and water always count as there.
- Tap a recipe to open it. Swipe or long-press it for **Add Missing to Shopping List**.

---

## Shopping

Add recipes to the shopping list from the card menu or the reading view. The list then:
- collects the ingredients of all selected recipes;
- adds up matching amounts (for example 200 g + 300 g flour = 500 g);
- adapts to the servings you set for each recipe;
- lets you tick off items while shopping;
- stays in sync across your devices through iCloud, including ticked items.

### Your own items
Type in items that aren't in any recipe. They are marked with an orange checkbox and a small pencil, and VoiceOver reads them as "My Item". The **My Items** entry under Recipes carries the same pencil.

### Add from Photo
With iOS 27 and Apple Intelligence, **Add from Photo** recognizes foods in a photo from the library or the camera, on the device. You check the proposed items and counts; only ticked items are added.

### By aisle
The list is grouped into ten aisles, in the order you walk through a shop, each with its own symbol:

Fruit & Vegetables · Bakery · Dairy & Eggs · Meat & Fish · Pantry · Baking · Spices · Frozen · Drinks · Other

Items are sorted on the device with built-in word lists in all five languages, which understand compound words and plurals ("cherry tomatoes" goes to Fruit & Vegetables, "tomato paste" to Pantry). Anything marked "frozen" always goes to Frozen, anything unknown to Other. Grouping is on by default; turn it off with **Group by Aisle** in the list's More (…) menu.

### Sharing the list
Share the list as text, or send it to a list in **Reminders**. If Reminders access was denied, the app offers to open Settings.

---

## Widgets

On iPhone and iPad, two Home Screen widgets are available in small, medium and large:
- **Recipe of the Day**: a different one of your recipes every day, recipes with a photo first; the photo fills the widget. Tap it to open the recipe in the app.
- **Shopping List**: the items still to buy, in aisle order when grouping is on. Tick items off right in the widget; the app takes the ticks over the next time it opens and syncs them through iCloud. Tap the widget to open the shopping list.

---

## Options and statistics

- **Inspire Me**: include or leave out favorites.
- **Introduction**: show the first-launch introduction again.
- **Statistics**: the number of recipes and favorites, and recipes per category. Categories without recipes are shown in grey.
- **Data**: delete all recipes, after a confirmation.

---

## Siri, Shortcuts and Spotlight

| Action | Example phrase |
|---|---|
| **Inspire me** | "Inspire me with FavoriteRecipes" |
| **Open recipe** | "Open Carbonara in FavoriteRecipes" |
| **Import recipe from link** | Available as an action in Shortcuts |

Each phrase has a second variant (for example "What should I cook with FavoriteRecipes"), and all of them exist in the five languages. Recipes are also indexed in **Spotlight**, so you can find and open them from system search.

---

## iPad and Mac

- Keyboard shortcuts: **⌘N** new recipe, **⌘I** import, and the **arrow keys** to move through the carousel and the steps in cooking mode.
- On the Mac, the window keeps its size and position between launches.
- Layouts adapt to large screens, split view and narrow windows, including devices with a side status column.
- On the outer screen of the folded iPhone Duo, the favorites tiles and the carousel card get smaller, so **Inspire Me** stays fully visible.
- The Mac app has no widgets.

---

## Accessibility

- VoiceOver labels, hints and custom actions on cards and controls.
- Dynamic Type: at the largest text sizes, a list replaces the card carousel.
- Reduce Motion is respected in the carousel and in transitions.
- Text on photos and coloured chips keeps sufficient contrast.
- Touch targets are at least 44 × 44 points.
- The UI tests run Apple's accessibility audits.

---

## Privacy

- Recipes are stored in your private iCloud database (CloudKit), the shopping list in the app's iCloud key-value storage. Without iCloud, both stay on the device.
- Text recognition and Apple Intelligence run entirely on the device.
- Widget data (recipe titles, small photos and the shopping list) is a local copy in the app's App Group, shared only with the app's own widgets. Nothing leaves the device for this.
- The app has no analytics, no tracking and no third-party code.
- Camera, Reminders and notification access is requested only when you use the feature that needs it. Photos are chosen with the system picker, which needs no access to your library.

See the full [Privacy Policy](PRIVACY.md) and the [Support](SUPPORT.md) page with answers to common questions.

---

## Requirements

| | Minimum |
|---|---|
| iOS / iPadOS | 26.2 |
| macOS (Mac Catalyst) | 26.2 |
| Xcode | 26.2 |

Apple Intelligence features need a device that supports it; the rest of the app works without it.

---

## Getting started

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

## Project structure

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
├── Pantry/                      What Can I Cook?
├── Shopping/                    Shopping list, aisles (Aisles/) and Reminders export
├── PhotoShopping/               Add from Photo: food recognition for the shopping list
├── Widgets/                     Writes the widget data and takes over ticks made in the widget
├── Assistant/                   On-device Apple Intelligence (Foundation Models)
├── AppIntents/                  Siri, Shortcuts and Spotlight
├── Navigation/                  AppNavigation: single entry point for links, shortcuts and intents
├── Onboarding/                  First-launch introduction
├── Undo/                        Undo for deleted recipes
├── Utilities/                   Model container setup, OCR, images, Mac windows, test support
├── Localizable.xcstrings        UI strings (symbol keys; en, de, es, it, fr)
├── InfoPlist.xcstrings          Permission texts and names
└── AppShortcuts.xcstrings       Siri phrases
FavoriteRecipesShare/            Share extension: sends links from other apps to the web import
FavoriteRecipesWidgets/          Recipe of the Day and Shopping List widgets, timer Live Activity
Shared/                          Data shared by app and widgets (timer attributes, widget snapshot, links)
FavoriteRecipesTests/            Unit tests
FavoriteRecipesUITests/          UI tests, including accessibility audits
```

---

## Architecture

- **SwiftData** with a single `@Model`, `Recipe`, synced through the CloudKit container `iCloud.de.marcus-deuss.FavoriteRecipes`. Because of CloudKit, all model properties have defaults or are optional.
- **Observable state**: app-wide models (`AppNavigation`, `ShoppingStore`, `TimerCenter`, `UndoDeleteModel`) are `@Observable` classes injected through the environment.
- **Navigation**: deep links, keyboard shortcuts, App Intents and the share extension all go through `AppNavigation.request(_:)`.
- **Widgets**: the app writes a small snapshot (recipe titles, small photos, shopping list) into the App Group `group.de.marcus-deuss.FavoriteRecipes`; the widgets only read it. Ticks made in the Shopping List widget are taken over by the app on its next launch. Widget taps open `favoriterecipes://recipe/<id>` or `favoriterecipes://shopping`, which go through `AppNavigation`.
- **Concurrency**: main-actor default isolation with approachable concurrency.
- **Localization** through string catalogs with symbol keys, e.g. `Text(.myRecipes)`.
- **No third-party dependencies**: SwiftUI and Apple frameworks only.

---

## License

Licensed under the **Apache License, Version 2.0**. See [LICENSE.md](LICENSE.md) for details.
