import QuickLook
import SwiftUI
import UIKit

/// Quick Look preview of a `.favoriterecipe` file, e.g. with the space bar in the Finder or in Files.
///
/// Quick Look extensions are UIKit view controllers; the recipe itself is drawn with SwiftUI.
final class PreviewViewController: UIViewController, QLPreviewingController {
    func preparePreviewOfFile(at url: URL) async throws {
        let file = try RecipeFile.read(from: url)
        let host = UIHostingController(rootView: RecipeFilePreview(file: file))
        addChild(host)
        host.view.frame = view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(host.view)
        host.didMove(toParent: self)
    }
}
