# App Store screenshots

Dark-mode screenshots in German (`de`) and English (`en`), with headline and subtitle.

| Folder | Device | Size (px) | Screens |
|---|---|---|---|
| `Mac/` | Mac (Mac Catalyst) | 2880 × 1800 | 4 |
| `iPhone/` | iPhone with Dynamic Island (medium display, 6.3") | 1206 × 2622 | 5 |
| `iPhoneLarge/` | iPhone with Dynamic Island (large display, 6.9") | 1320 × 2868 | 5 |
| `iPad/` | iPad 13" (iPad Pro 13-inch) | 2064 × 2752 | 4 |
| `iPhoneDuo/` | iPhone Duo, outer display (closed) | 1398 × 2034 | 5 |
| `iPhoneDuoInner/` | iPhone Duo, inner display (open, landscape) | 2853 × 2007 | 5 |

`Raw/` holds the unedited captures; `Tools/` makes everything again:

1. `Tools/capture-simulators.sh` – iPhone, iPad and iPhone Duo via the UI test `AppStoreScreenshotsUITests`.
2. `Tools/capture-duo-inner.sh` – iPhone Duo inner display (open the Duo first; UI tests only see the outer display). The context menu shot is taken by hand, see the script.
3. `Tools/capture-mac.sh <FavoriteRecipes.app>` – Mac window captures.
4. `swift Design/AppStore/Tools/compose.swift` – background, texts and device frames. Headlines are in `captions` there.

The app shows the sample recipes from `ShowcaseData` when it is started with `-ui-testing -ui-showcase`;
`-ui-showcase-screen reading|cooking|shopping` opens a screen directly.
