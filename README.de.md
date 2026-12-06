# FavoriteRecipes

[English](README.md) · **Deutsch**

FavoriteRecipes ist ein persönliches Kochbuch für **iPhone**, **iPad** und **Mac** (Mac Catalyst). Die App sammelt Rezepte aus dem Web, aus Kochbüchern, PDFs und von Freunden, zeigt sie als Fotokarten und hilft beim Kochen und Einkaufen. Rezepte werden über iCloud synchronisiert; alles, was ein Rezept liest oder umschreibt, läuft auf dem Gerät.

Die App gibt es auf **Deutsch, Englisch, Spanisch, Italienisch und Französisch**. Sie verwendet nur SwiftUI, SwiftData und andere Apple-Frameworks, ohne Abhängigkeiten von Drittanbietern.

---

## Inhalt

- [Die App im Überblick](#die-app-im-überblick)
- [Rezepte sammeln](#rezepte-sammeln)
- [Rezepte durchstöbern](#rezepte-durchstöbern)
- [Rezepte bearbeiten](#rezepte-bearbeiten)
- [Kochen](#kochen)
- [Einkaufen](#einkaufen)
- [Optionen und Statistik](#optionen-und-statistik)
- [Siri, Kurzbefehle und Spotlight](#siri-kurzbefehle-und-spotlight)
- [iPad und Mac](#ipad-und-mac)
- [Barrierefreiheit](#barrierefreiheit)
- [Datenschutz](#datenschutz)
- [Voraussetzungen](#voraussetzungen)
- [Erste Schritte](#erste-schritte)
- [Projektstruktur](#projektstruktur)
- [Architektur](#architektur)
- [Lizenz](#lizenz)

---

## Die App im Überblick

Die App hat vier Tabs:

| Tab | Inhalt |
|---|---|
| **Rezepte** | Deine Sammlung als wischbare Fotokarten, mit Favoriten, Suche, Filtern und Sortierung |
| **Einkauf** | Eine Einkaufsliste aus den Rezepten, die du auswählst |
| **Optionen** | Einstellungen für „Inspirier mich“, die Einführung, Statistik und Datenverwaltung |
| **Info** | Version und eine kurze Beschreibung der App |

Beim ersten Start stellt eine kurze Einführung die wichtigsten Funktionen vor. Du kannst sie in den Optionen jederzeit wieder aufrufen.

---

## Rezepte sammeln

### Import aus dem Web
Füge den Link zu einer Rezeptseite ein, und die App liest die Rezeptdaten der Seite (schema.org JSON-LD). Sie übernimmt Name, Foto, Zutaten, Arbeitsschritte, Vorbereitungs- und Kochzeit, Portionen und Quelle. Außerdem schlägt sie eine Kategorie vor und entfernt Zusätze wie „– Rezept“ oder „Recipe“ aus dem Titel.

Eine Seite lässt sich auch ohne Kopieren des Links an die App schicken:
- aus Safari oder einer anderen App über die **Teilen-Erweiterung**;
- mit dem Kurzbefehl **„Rezept aus Link importieren“** oder mit Siri.

### Kochbuchseiten und PDFs scannen
Fotografiere eine Seite aus einem Kochbuch oder einen handschriftlichen Zettel, oder füge ein PDF hinzu. Der Text wird auf dem Gerät mit Vision und PDFKit erkannt. Das Originalfoto oder -PDF bleibt beim Rezept, sodass du die Vorlage jederzeit ansehen kannst.

### Apple Intelligence
Auf Geräten mit Apple Intelligence bereitet die App gescannten Text mit den Foundation Models auf dem Gerät auf:
- sie trennt Zutaten von Arbeitsschritten;
- sie schlägt Korrekturen, einen Titel und eine Kategorie vor;
- du prüfst jede vorgeschlagene Änderung, bevor sie übernommen wird.

Dabei wird nichts an einen Server gesendet. Auf Geräten ohne Apple Intelligence funktioniert der Rest der App unverändert.

### Rezeptdateien
Teile ein Rezept als `.favoriterecipe`-Datei über AirDrop, Nachrichten oder Mail. Wer die Datei öffnet, bekommt das Rezept samt Foto in die eigene Sammlung.

### Eigene Rezepte
Lege Rezepte von Hand an, mit einem Foto aus der Mediathek oder der Kamera. Fotos werden auf höchstens 1 MB komprimiert, damit die Sammlung klein bleibt und schnell synchronisiert.

---

## Rezepte durchstöbern

### Karten-Karussell
Rezepte erscheinen als große Fotokarten in einem 3D-Karussell. Jede Karte zeigt Foto, Name, Kategorie, Bewertung und ein Favoriten-Abzeichen sowie einen Teilen-Button. Wische, um zwischen den Karten zu wechseln. Tippe auf eine Karte, um die Leseansicht zu öffnen; ein Tipp auf eine seitlich hervorschauende Nachbarkarte wechselt zu ihr.

Langes Drücken auf eine Karte öffnet ein Menü mit Vorschau:
- eine Zeile mit Schnellaktionen: Favorit, Kochmodus und Bearbeiten;
- zur Einkaufsliste hinzufügen und duplizieren;
- löschen, was sich über ein Banner rückgängig machen lässt.

### Leseansicht
Die Leseansicht zeigt das ganze Rezept auf einem Bildschirm:
- Foto, Bewertung, Kategorie und Tags;
- Portionen sowie Vorbereitungs-, Koch- und Gesamtzeit;
- Zutaten, dazu das gescannte Foto oder PDF der Vorlage;
- nummerierte Arbeitsschritte und Notizen;
- Quellen-Link und Kochverlauf.

Von hier aus startest du den Kochmodus, bearbeitest das Rezept, markierst es als Favorit, setzt es auf die Einkaufsliste oder teilst es.

### Favoriten
Favoriten erscheinen in einer eigenen Leiste über dem Karussell und sind so immer nur einen Tipp entfernt.

### Suchen, filtern und sortieren
- **Suche** durchsucht Namen, Zutaten, Notizen und Tags.
- **Filter** nach Kategorie, Mindestbewertung und Tag.
- **Sortierung** nach neuesten, ältesten, Name, Bewertung oder zuletzt gekocht.

Kategorien: Fleisch · Nudeln · Fisch · Vegetarisch · Vegan · Salat · Suppe · Brot · Frühstück · Kuchen · Kekse · Desserts · Getränke.

### Inspirier mich
Keine Idee? **Inspirier mich** wählt ein zufälliges Rezept. In den Optionen legst du fest, ob Favoriten dabei sein sollen.

---

## Rezepte bearbeiten

Der Editor umfasst alles, was ein Rezept enthalten kann:
- Name, Foto, Kategorie, Bewertung und Tags;
- Portionen und Zeiten;
- Zutaten als Text, als Foto oder als PDF;
- Arbeitsschritte, Notizen und Quellen-Link;
- Kochverlauf.

Rezepte lassen sich als Ausgangspunkt für eine Variante duplizieren. Gelöschte Rezepte stellst du über das Rückgängig-Banner wieder her.

---

## Kochen

### Kochmodus
Der Kochmodus zeigt einen Arbeitsschritt nach dem anderen in großer Schrift, die Zutaten auf einem eigenen Tab. Hake Zutaten ab, während du kochst. Der Bildschirm bleibt an, solange der Kochmodus offen ist.

### Portionen und Einheiten
Zutaten werden in Menge, Einheit und Namen zerlegt. Dadurch kann die App:
- Mengen auf beliebig viele Portionen umrechnen;
- zwischen metrischen und imperialen Einheiten umrechnen oder die Originaleinheiten beibehalten.

### Schritt-Timer
Zeitangaben in einem Schritt („10 Minuten köcheln lassen“) werden zu Timer-Buttons. Mehrere Timer können gleichzeitig laufen. Ist ein Timer abgelaufen, erhältst du eine Mitteilung. Solange Timer laufen, zeigt eine **Live Activity** sie auf dem Sperrbildschirm und in der Dynamic Island.

### Kochverlauf
Nach dem Kochen trägst du das Datum mit einer Notiz ein, etwa „nächstes Mal weniger Salz“. Der Verlauf erscheint in der Leseansicht, und du kannst die Sammlung danach sortieren, wann du ein Rezept zuletzt gekocht hast.

---

## Einkaufen

Setze Rezepte über das Kartenmenü oder die Leseansicht auf die Einkaufsliste. Die Liste:
- sammelt die Zutaten aller ausgewählten Rezepte;
- addiert gleiche Zutaten (zum Beispiel 200 g + 300 g Mehl = 500 g);
- passt sich an die Portionen an, die du je Rezept einstellst;
- lässt dich Einträge beim Einkaufen abhaken;
- bleibt über iCloud auf allen Geräten gleich, auch die abgehakten Einträge.

Teile die Liste als Text oder übertrage sie in eine Liste der **Erinnerungen**. Wurde der Zugriff auf Erinnerungen verweigert, bietet die App an, die Einstellungen zu öffnen.

---

## Optionen und Statistik

- **Inspirier mich**: Favoriten einbeziehen oder auslassen.
- **Einführung**: die Einführung vom ersten Start erneut zeigen.
- **Statistik**: Anzahl der Rezepte und Favoriten sowie Rezepte je Kategorie. Kategorien ohne Rezepte erscheinen grau.
- **Daten**: alle Rezepte löschen, nach einer Rückfrage.

---

## Siri, Kurzbefehle und Spotlight

| Aktion | Beispielsatz |
|---|---|
| **Inspirier mich** | „Inspirier mich mit FavoriteRecipes“ |
| **Rezept öffnen** | „Öffne Carbonara in FavoriteRecipes“ |
| **Rezept aus Link importieren** | Als Aktion in der Kurzbefehle-App |

Zu jedem Satz gibt es eine zweite Variante (zum Beispiel „Was soll ich mit FavoriteRecipes kochen“), und alle gibt es in den fünf Sprachen. Rezepte werden außerdem in **Spotlight** aufgenommen, sodass du sie über die Systemsuche findest und öffnest.

---

## iPad und Mac

- Tastaturkurzbefehle: **⌘N** neues Rezept, **⌘I** importieren und die **Pfeiltasten**, um durch das Karussell und die Schritte im Kochmodus zu blättern.
- Auf dem Mac behält das Fenster Größe und Position zwischen den Starts.
- Die Layouts passen sich großen Bildschirmen, Split View und schmalen Fenstern an, auch Geräten mit seitlicher Statusspalte.

---

## Barrierefreiheit

- VoiceOver-Beschriftungen, Hinweise und eigene Aktionen auf Karten und Bedienelementen.
- Dynamic Type: bei den größten Schriftgrößen ersetzt eine Liste das Karten-Karussell.
- „Bewegung reduzieren“ wird im Karussell und bei Übergängen beachtet.
- Text auf Fotos und farbigen Chips behält ausreichenden Kontrast.
- Tippflächen sind mindestens 44 × 44 Punkt groß.
- Die UI-Tests führen Apples Barrierefreiheits-Audits aus.

---

## Datenschutz

- Rezepte liegen in deiner privaten iCloud-Datenbank (CloudKit), die Einkaufsliste im iCloud-Schlüsselwertspeicher der App. Ohne iCloud bleibt beides auf dem Gerät.
- Texterkennung und Apple Intelligence laufen vollständig auf dem Gerät.
- Die App enthält keine Analyse, kein Tracking und keinen Code von Drittanbietern.
- Zugriff auf Kamera, Erinnerungen und Mitteilungen wird erst angefragt, wenn du die jeweilige Funktion nutzt. Fotos wählst du über die Fotoauswahl des Systems, die keinen Zugriff auf deine Mediathek braucht.

Siehe die vollständige [Datenschutzerklärung](PRIVACY.de.md) und die [Support-Seite](SUPPORT.de.md) mit Antworten auf häufige Fragen.

---

## Voraussetzungen

| | Mindestens |
|---|---|
| iOS / iPadOS | 26.2 |
| macOS (Mac Catalyst) | 26.2 |
| Xcode | 26.2 |

Funktionen mit Apple Intelligence brauchen ein Gerät, das sie unterstützt; der Rest der App funktioniert auch ohne.

---

## Erste Schritte

1. Repository klonen:
   ```bash
   git clone https://github.com/Marcus1068/FavoriteRecipes.git
   cd FavoriteRecipes
   ```

2. **FavoriteRecipes.xcodeproj** in Xcode öffnen.

3. Gerät oder Simulator wählen und **⌘R** drücken.

> **iCloud-Sync** braucht ein Signing-Team mit der Capability iCloud (CloudKit). Ohne sie speichert die App nur auf dem Gerät.

### Bauen und testen auf der Kommandozeile

```bash
xcodebuild -project FavoriteRecipes.xcodeproj -scheme FavoriteRecipes \
  -destination 'platform=iOS Simulator,name=iPhone 17' build

# Unit-Tests (Swift Testing)
xcodebuild -project FavoriteRecipes.xcodeproj -scheme FavoriteRecipes \
  -destination 'platform=iOS Simulator,name=iPhone 17' test -only-testing:FavoriteRecipesTests

# UI-Tests (XCTest)
xcodebuild -project FavoriteRecipes.xcodeproj -scheme FavoriteRecipesUITests \
  -destination 'platform=iOS Simulator,name=iPhone 17' test

swiftlint   # Konfiguration in .swiftlint.yml
```

UI-Tests starten die App mit `-ui-testing`. Dann nutzt sie einen In-Memory-Speicher mit drei Beispielrezepten (siehe `Utilities/UITestSupport.swift`).

---

## Projektstruktur

```
FavoriteRecipes/                 App-Target
├── FavoriteRecipesApp.swift     Model-Container und app-weiter Zustand
├── ContentView.swift            Tabs: Rezepte, Einkauf, Optionen, Info
├── Models/                      Recipe (@Model) mit Erweiterungen, Kategorien, Filter, Sortierung
├── Views/                       Rezepte-Bildschirm, Karussell, Karten, Leseansicht, Editor
├── Import/                      Web-Import (schema.org JSON-LD)
├── Exchange/                    Dateiformat .favoriterecipe
├── Ingredients/                 Zutaten-Parser, Einheiten, Skalierung und Umrechnung
├── Cooking/                     Kochmodus, Schritt-Timer, TimerCenter
├── Shopping/                    Einkaufsliste und Export in Erinnerungen
├── Assistant/                   Apple Intelligence auf dem Gerät (Foundation Models)
├── AppIntents/                  Siri, Kurzbefehle und Spotlight
├── Navigation/                  AppNavigation: zentraler Einstieg für Links, Kurzbefehle und Intents
├── Onboarding/                  Einführung beim ersten Start
├── Undo/                        Rückgängig für gelöschte Rezepte
├── Utilities/                   Container-Setup, Texterkennung, Bilder, Mac-Fenster, Test-Unterstützung
├── Localizable.xcstrings        UI-Texte (Symbol-Keys; en, de, es, it, fr)
├── InfoPlist.xcstrings          Berechtigungstexte und Namen
└── AppShortcuts.xcstrings       Siri-Sätze
FavoriteRecipesShare/            Teilen-Erweiterung: schickt Links aus anderen Apps an den Web-Import
FavoriteRecipesWidgets/          Live Activity für laufende Timer
Shared/                          TimerActivityAttributes, von App und Widget genutzt
FavoriteRecipesTests/            Unit-Tests
FavoriteRecipesUITests/          UI-Tests, inklusive Barrierefreiheits-Audits
```

---

## Architektur

- **SwiftData** mit einem einzigen `@Model`, `Recipe`, synchronisiert über den CloudKit-Container `iCloud.de.marcus-deuss.FavoriteRecipes`. Wegen CloudKit haben alle Model-Properties Standardwerte oder sind optional.
- **Beobachtbarer Zustand**: app-weite Modelle (`AppNavigation`, `ShoppingStore`, `TimerCenter`, `UndoDeleteModel`) sind `@Observable`-Klassen, die über das Environment weitergegeben werden.
- **Navigation**: Deep Links, Tastaturkurzbefehle, App Intents und die Teilen-Erweiterung laufen alle über `AppNavigation.request(_:)`.
- **Concurrency**: Main-Actor als Standard-Isolation, mit Approachable Concurrency.
- **Lokalisierung** über String-Kataloge mit Symbol-Keys, z. B. `Text(.myRecipes)`.
- **Keine Abhängigkeiten von Drittanbietern**: nur SwiftUI und Apple-Frameworks.

---

## Lizenz

Lizenziert unter der **Apache License, Version 2.0**. Details in [LICENSE.md](LICENSE.md).
