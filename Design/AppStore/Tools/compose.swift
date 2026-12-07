// Composes App Store screenshots: gradient background, headline, subtitle and the raw
// screenshot in a device frame. Run from the project folder:
//
//     swift Design/AppStore/Tools/compose.swift [device|all] [de,en,es,it,fr]
//
// Reads  Design/AppStore/Raw/<lang>/<device>_<nn>_<screen>.png
// Writes Design/AppStore/<Platform>/<lang>/<nn>_<screen>.png (opaque PNG, App Store sizes).
import AppKit

struct Platform {
    let device: String      // prefix of the raw files
    let folder: String      // output folder
    let size: CGSize        // App Store pixel size
    let cornerRatio: Double // screen corner radius relative to the screenshot width
    let bezelRatio: Double  // bezel width relative to the screenshot width; 0 = no device frame
    let screens: [String]
}

let platforms = [
    Platform(device: "iphone", folder: "iPhone", size: CGSize(width: 1206, height: 2622),
             cornerRatio: 0.125, bezelRatio: 0.028, screens: ["recipes", "reading", "cooking", "shopping", "contextMenu"]),
    // Same captures (iPhone 18 Pro Max), in the size for iPhone with Dynamic Island (large display, 6.9").
    Platform(device: "iphone", folder: "iPhoneLarge", size: CGSize(width: 1320, height: 2868),
             cornerRatio: 0.125, bezelRatio: 0.028, screens: ["recipes", "reading", "cooking", "shopping", "contextMenu"]),
    Platform(device: "ipad", folder: "iPad", size: CGSize(width: 2064, height: 2752),
             cornerRatio: 0.03, bezelRatio: 0.02, screens: ["recipes", "reading", "cooking", "shopping"]),
    Platform(device: "duo", folder: "iPhoneDuo", size: CGSize(width: 1398, height: 2034),
             cornerRatio: 0.06, bezelRatio: 0.025, screens: ["recipes", "reading", "cooking", "shopping", "contextMenu"]),
    Platform(device: "duoinner", folder: "iPhoneDuoInner", size: CGSize(width: 2853, height: 2007),
             cornerRatio: 0.03, bezelRatio: 0.015, screens: ["recipes", "reading", "cooking", "shopping", "contextMenu"]),
    Platform(device: "mac", folder: "Mac", size: CGSize(width: 2880, height: 1800),
             cornerRatio: 0, bezelRatio: 0, screens: ["recipes", "reading", "cooking", "shopping", "grid"]),
]

/// Headline and subtitle per screen and language.
let captions: [String: [String: (String, String)]] = [
    "de": [
        "recipes": ("Alle Lieblingsrezepte an einem Ort", "Als Fotokarten – auf iPhone, iPad und Mac"),
        "reading": ("Das ganze Rezept auf einen Blick", "Zutaten, Schritte, Zeiten und Notizen"),
        "cooking": ("Kochen Schritt für Schritt", "Mit Timern direkt aus dem Rezept"),
        "shopping": ("Die Einkaufsliste schreibt sich selbst", "Zutaten mehrerer Rezepte, automatisch addiert"),
        "contextMenu": ("Alles mit einem Griff", "Favorit, Kochmodus, Einkaufsliste und mehr"),
        "grid": ("Als Raster auf dem Mac", "Alle Rezepte auf einen Blick, mit Menüs und Tastenkürzeln"),
    ],
    "en": [
        "recipes": ("All your favorite recipes in one place", "As photo cards – on iPhone, iPad and Mac"),
        "reading": ("The whole recipe at a glance", "Ingredients, steps, times and notes"),
        "cooking": ("Cook step by step", "With timers straight from the recipe"),
        "shopping": ("Your shopping list writes itself", "Ingredients from several recipes, added up for you"),
        "contextMenu": ("Everything at your fingertips", "Favorite, cooking mode, shopping list and more"),
        "grid": ("A grid view on the Mac", "All your recipes at a glance, with menus and shortcuts"),
    ],
    "es": [
        "recipes": ("Todas tus recetas favoritas en un solo lugar", "Como tarjetas con foto – en iPhone, iPad y Mac"),
        "reading": ("La receta completa de un vistazo", "Ingredientes, pasos, tiempos y notas"),
        "cooking": ("Cocina paso a paso", "Con temporizadores sacados de la receta"),
        "shopping": ("Tu lista de la compra se escribe sola", "Ingredientes de varias recetas, sumados por ti"),
        "contextMenu": ("Todo a mano", "Favoritas, modo cocina, lista de la compra y más"),
        "grid": ("Vista en cuadrícula en el Mac", "Todas tus recetas de un vistazo, con menús y atajos"),
    ],
    "it": [
        "recipes": ("Tutte le tue ricette preferite in un unico posto", "Come schede con foto – su iPhone, iPad e Mac"),
        "reading": ("Tutta la ricetta a colpo d'occhio", "Ingredienti, passaggi, tempi e note"),
        "cooking": ("Cucina passo dopo passo", "Con i timer presi direttamente dalla ricetta"),
        "shopping": ("La lista della spesa si scrive da sola", "Ingredienti di più ricette, sommati per te"),
        "contextMenu": ("Tutto a portata di mano", "Preferiti, modalità cucina, lista della spesa e altro"),
        "grid": ("Vista a griglia sul Mac", "Tutte le ricette a colpo d'occhio, con menu e scorciatoie"),
    ],
    "fr": [
        "recipes": ("Toutes vos recettes préférées au même endroit", "En cartes illustrées – sur iPhone, iPad et Mac"),
        "reading": ("Toute la recette d'un coup d'œil", "Ingrédients, étapes, temps et remarques"),
        "cooking": ("Cuisinez étape par étape", "Avec des minuteurs tirés de la recette"),
        "shopping": ("Votre liste de courses s'écrit toute seule", "Les ingrédients de plusieurs recettes, additionnés pour vous"),
        "contextMenu": ("Tout à portée de main", "Favoris, mode cuisine, liste de courses et plus"),
        "grid": ("Une grille sur Mac", "Toutes vos recettes d'un coup d'œil, avec menus et raccourcis"),
    ],
]

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appending(path: "Design/AppStore")

func rawFile(lang: String, device: String, screen: String) -> URL? {
    let dir = root.appending(path: "Raw/\(lang)")
    let files = (try? FileManager.default.contentsOfDirectory(atPath: dir.path())) ?? []
    return files.first { $0.hasPrefix(device + "_") && $0.hasSuffix("_\(screen).png") }.map { dir.appending(path: $0) }
}

func compose(platform: Platform, lang: String, index: Int, screen: String) throws {
    guard let url = rawFile(lang: lang, device: platform.device, screen: screen),
          let shot = NSImage(contentsOf: url),
          let shotRep = shot.representations.first
    else { print("missing \(platform.device) \(lang) \(screen)"); return }
    let shotSize = CGSize(width: shotRep.pixelsWide, height: shotRep.pixelsHigh)
    // A platform without a fixed App Store size uses its own screen size, scaled up for room.
    let size = platform.size == .zero
        ? CGSize(width: (shotSize.width * 1.25).rounded(), height: (shotSize.height * 1.25).rounded())
        : platform.size
    let width = Int(size.width), height = Int(size.height)

    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { return }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)

    // Background: deep indigo to violet, like the template, with a soft glow at the top.
    let gradient = NSGradient(colors: [
        NSColor(srgbRed: 0.10, green: 0.07, blue: 0.22, alpha: 1),
        NSColor(srgbRed: 0.30, green: 0.13, blue: 0.45, alpha: 1),
        NSColor(srgbRed: 0.42, green: 0.16, blue: 0.48, alpha: 1),
    ])!
    gradient.draw(in: CGRect(origin: .zero, size: size), angle: -70)
    let glow = NSGradient(colors: [NSColor(srgbRed: 0.65, green: 0.35, blue: 0.95, alpha: 0.35), .clear])!
    glow.draw(fromCenter: CGPoint(x: size.width * 0.5, y: size.height * 0.95), radius: 0,
              toCenter: CGPoint(x: size.width * 0.5, y: size.height * 0.95), radius: max(size.width, size.height) * 0.6,
              options: [])

    // Text.
    let (title, subtitle) = captions[lang]![screen]!
    let isLandscape = size.width > size.height
    let titleSize = isLandscape ? size.height * 0.062 : size.width * 0.072
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    paragraph.lineBreakMode = .byWordWrapping
    let titleAttributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: titleSize, weight: .bold),
        .foregroundColor: NSColor.white, .paragraphStyle: paragraph, .kern: -titleSize * 0.01,
    ]
    let subtitleAttributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: titleSize * 0.5, weight: .regular),
        .foregroundColor: NSColor.white.withAlphaComponent(0.8), .paragraphStyle: paragraph,
    ]
    let textWidth = size.width * (isLandscape ? 0.8 : 0.86)
    let titleString = NSAttributedString(string: title, attributes: titleAttributes)
    let subtitleString = NSAttributedString(string: subtitle, attributes: subtitleAttributes)
    let titleBox = titleString.boundingRect(with: CGSize(width: textWidth, height: .greatestFiniteMagnitude),
                                            options: [.usesLineFragmentOrigin, .usesFontLeading])
    let subtitleBox = subtitleString.boundingRect(with: CGSize(width: textWidth, height: .greatestFiniteMagnitude),
                                                  options: [.usesLineFragmentOrigin, .usesFontLeading])
    let top = size.height * (isLandscape ? 0.06 : 0.05)
    let titleY = size.height - top - titleBox.height
    titleString.draw(with: CGRect(x: (size.width - textWidth) / 2, y: titleY, width: textWidth, height: titleBox.height),
                     options: [.usesLineFragmentOrigin, .usesFontLeading])
    let subtitleY = titleY - titleSize * 0.35 - subtitleBox.height
    subtitleString.draw(with: CGRect(x: (size.width - textWidth) / 2, y: subtitleY, width: textWidth, height: subtitleBox.height),
                        options: [.usesLineFragmentOrigin, .usesFontLeading])

    // Screenshot area below the text. Phones and tablets run off the bottom edge a little.
    let gap = titleSize * 0.9
    let bottomBleed = isLandscape ? -size.height * 0.05 : size.height * 0.06
    let available = CGRect(x: size.width * 0.07, y: -bottomBleed,
                           width: size.width * 0.86, height: subtitleY - gap + bottomBleed)
    let bezel = shotSize.width * platform.bezelRatio
    let framed = CGSize(width: shotSize.width + bezel * 2, height: shotSize.height + bezel * 2)
    let scale = min(available.width / framed.width, available.height / framed.height)
    let frameRect = CGRect(x: (size.width - framed.width * scale) / 2,
                           y: available.maxY - framed.height * scale,
                           width: framed.width * scale, height: framed.height * scale)
    let screenRect = frameRect.insetBy(dx: bezel * scale, dy: bezel * scale)
    let radius = shotSize.width * platform.cornerRatio * scale

    // Shadow.
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.55)
    shadow.shadowBlurRadius = size.width * 0.03
    shadow.shadowOffset = CGSize(width: 0, height: -size.width * 0.01)
    shadow.set()
    if platform.bezelRatio > 0 {
        NSColor(srgbRed: 0.06, green: 0.06, blue: 0.07, alpha: 1).setFill()
        NSBezierPath(roundedRect: frameRect, xRadius: radius + bezel * scale, yRadius: radius + bezel * scale).fill()
    } else {
        // Mac window: the capture already has rounded corners and transparency around them.
        shot.draw(in: screenRect)
    }
    NSGraphicsContext.restoreGraphicsState()

    if platform.bezelRatio > 0 {
        // A thin light edge on the bezel, then the screen.
        NSColor.white.withAlphaComponent(0.18).setStroke()
        let edge = NSBezierPath(roundedRect: frameRect.insetBy(dx: 1.5, dy: 1.5),
                                xRadius: radius + bezel * scale, yRadius: radius + bezel * scale)
        edge.lineWidth = 3
        edge.stroke()
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(roundedRect: screenRect, xRadius: radius, yRadius: radius).addClip()
        shot.draw(in: screenRect)
        NSGraphicsContext.restoreGraphicsState()
    } else {
        shot.draw(in: screenRect)
    }

    NSGraphicsContext.current = nil
    guard let image = context.makeImage() else { return }
    let outDir = root.appending(path: "\(platform.folder)/\(lang)")
    try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
    let out = outDir.appending(path: String(format: "%02d_%@.png", index, screen))
    let rep = NSBitmapImageRep(cgImage: image)
    try rep.representation(using: .png, properties: [:])!.write(to: out)
    print("\(platform.folder)/\(lang)/\(out.lastPathComponent)  \(width)×\(height)")
}

// Optional arguments: a device prefix ("iphone", or "all") and the languages ("es,it,fr").
let arguments = Array(CommandLine.arguments.dropFirst())
let only = arguments.first.flatMap { $0 == "all" ? nil : $0 }
let languages = arguments.count > 1 ? arguments[1].split(separator: ",").map(String.init) : ["de", "en", "es", "it", "fr"]
for platform in platforms where only == nil || only == platform.device {
    for lang in languages {
        for (index, screen) in platform.screens.enumerated() {
            try compose(platform: platform, lang: lang, index: index + 1, screen: screen)
        }
    }
}
