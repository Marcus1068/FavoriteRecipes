#if targetEnvironment(macCatalyst)
import UIKit

@MainActor
enum MacWindowManager {

    static let minSize     = CGSize(width: 820,  height: 600)
    static let defaultSize = CGSize(width: 1100, height: 780)

    private static let userDefaultsKey = "mac.windowFrame"
    private static let autosaveName    = "FavoriteRecipesMain"

    // MARK: - Settings, About, recipe and cooking windows

    /// Sessions of the extra windows. Their frames are never saved, so they can't replace
    /// the main window's saved frame.
    private static var auxiliarySessionIDs: Set<String> = []

    static func isAuxiliary(_ scene: UIWindowScene) -> Bool {
        auxiliarySessionIDs.contains(scene.session.persistentIdentifier)
    }

    /// Gives an extra window its size, centred on the screen. With a `minimumSize` the user
    /// can resize it; without one it keeps `size`. Each further window opens a little lower
    /// and to the right, so windows don't hide each other exactly.
    static func configureAuxiliary(_ scene: UIWindowScene, size: CGSize, minimumSize: CGSize? = nil) {
        // Only the first time: the view also moves between windows when the window is rebuilt.
        guard auxiliarySessionIDs.insert(scene.session.persistentIdentifier).inserted else { return }
        let restrictions = scene.sizeRestrictions
        restrictions?.minimumSize = minimumSize ?? size
        restrictions?.maximumSize = minimumSize == nil
            ? size
            : CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        restrictions?.allowsFullScreen = minimumSize != nil
        let screen = scene.screen.bounds
        let cascade = CGFloat(openAuxiliaryCount(besides: scene) % 8) * 26
        let frame = CGRect(x: max(0, (screen.width - size.width) / 2) + cascade,
                           y: max(0, (screen.height - size.height) / 3) + cascade,
                           width: min(size.width, screen.width), height: min(size.height, screen.height))
        // After the scene delegate's own first update, which would otherwise win.
        Task { @MainActor in
            scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.Mac(systemFrame: frame), errorHandler: nil)
        }
    }

    /// How many other extra windows are open right now.
    private static func openAuxiliaryCount(besides scene: UIWindowScene) -> Int {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0 !== scene && isAuxiliary($0) }
            .count
    }

    // MARK: - Frame persistence

    /// Saves the current window frame.  Reads from `effectiveGeometry`,
    /// which is in the same coordinate space as the `systemFrame` we pass
    /// to `requestGeometryUpdate`.
    static func saveFrame(for scene: UIWindowScene) {
        guard !isAuxiliary(scene) else { return }
        let frame = scene.effectiveGeometry.systemFrame

        guard frame.width >= minSize.width, frame.height >= minSize.height else { return }

        UserDefaults.standard.set(
            ["x": frame.origin.x, "y": frame.origin.y, "w": frame.width, "h": frame.height],
            forKey: userDefaultsKey
        )
        UserDefaults.standard.synchronize()
    }

    /// Returns the saved frame if it is valid and on-screen, otherwise nil.
    static func savedFrame(for scene: UIWindowScene) -> CGRect? {
        guard
            let saved = UserDefaults.standard.dictionary(forKey: userDefaultsKey) as? [String: Double],
            let x = saved["x"], let y = saved["y"],
            let w = saved["w"], let h = saved["h"],
            w >= minSize.width, h >= minSize.height
        else { return nil }

        let frame = CGRect(x: x, y: y, width: w, height: h)
        // Reject frames that are off-screen (e.g. secondary display removed).
        return scene.screen.bounds.intersects(frame.insetBy(dx: 80, dy: 80)) ? frame : nil
    }

    /// A sensible default: centred on the current screen.
    static func defaultFrame(for scene: UIWindowScene) -> CGRect {
        let screenBounds = scene.screen.bounds
        return CGRect(
            x: (screenBounds.width  - defaultSize.width)  / 2,
            y: (screenBounds.height - defaultSize.height) / 2,
            width: defaultSize.width,
            height: defaultSize.height
        )
    }

    // MARK: - NSWindow autosave (belt-and-suspenders)

    /// Registers the NSWindow autosave name so AppKit also tracks frame
    /// changes automatically.  Uses safe selector checks — never crashes even
    /// if the API changes in a future SDK.
    static func registerNSWindowAutosave(for scene: UIWindowScene) {
        guard !isAuxiliary(scene) else { return }
        guard let uiWindow = scene.windows.first else { return }
        let getSel = NSSelectorFromString("nsWindow")
        guard uiWindow.responds(to: getSel),
              let nsWindow = uiWindow.perform(getSel)?.takeUnretainedValue() as? NSObject
        else { return }

        let setSel = NSSelectorFromString("setFrameAutosaveName:")
        guard nsWindow.responds(to: setSel) else { return }
        nsWindow.perform(setSel, with: autosaveName)
    }
}
#endif
