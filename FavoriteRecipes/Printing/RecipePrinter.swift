import PDFKit
import UIKit
import WebKit

/// Prints a recipe, or renders it as PDF pages. On the Mac the print dialog also saves as PDF.
///
/// SwiftUI has no printing API on iOS and Mac Catalyst, so this uses UIKit's print system.
/// The page is laid out by a web view: it spreads the recipe over as many pages as needed and,
/// unlike `UIMarkupTextPrintFormatter`, also draws the embedded photos.
enum RecipePrinter {
    /// The web view of the print job that is showing; kept alive until the dialog closes.
    private static var printingView: WKWebView?

    /// Shows the print dialog for the recipe.
    static func print(_ recipe: Recipe) {
        let html = document(for: recipe).html
        let name = recipe.displayName
        Task {
            let webView = await loadedWebView(html: html)
            printingView = webView
            let info = UIPrintInfo.printInfo()
            info.outputType = .general
            info.jobName = name
            let controller = UIPrintInteractionController.shared
            controller.printInfo = info
            controller.printFormatter = webView.viewPrintFormatter()
            controller.present(animated: true) { _, _, _ in
                printingView = nil
            }
        }
    }

    /// The recipe as a PDF on A4 pages, laid out as the print dialog would print it.
    /// The tests use it to check the pages.
    static func pdfData(for recipe: Recipe) async -> Data {
        let webView = await loadedWebView(html: document(for: recipe).html)
        let renderer = UIPrintPageRenderer()
        renderer.addPrintFormatter(webView.viewPrintFormatter(), startingAtPageAt: 0)
        let paper = CGRect(x: 0, y: 0, width: 595, height: 842)
        renderer.setValue(paper, forKey: "paperRect")
        renderer.setValue(paper.insetBy(dx: 36, dy: 36), forKey: "printableRect")

        let data = NSMutableData()
        UIGraphicsBeginPDFContextToData(data, paper, nil)
        renderer.prepare(forDrawingPages: NSRange(location: 0, length: renderer.numberOfPages))
        for page in 0..<renderer.numberOfPages {
            UIGraphicsBeginPDFPage()
            renderer.drawPage(at: page, in: UIGraphicsGetPDFContextBounds())
        }
        UIGraphicsEndPDFContext()
        return data as Data
    }

    // MARK: - Page

    private static func document(for recipe: Recipe) -> RecipePrintDocument {
        RecipePrintDocument(
            recipe: recipe,
            photoJPEG: recipe.recipeImageData.flatMap { jpeg(from: $0, maxPixelSize: 1600) },
            ingredientImagesJPEG: ingredientImages(of: recipe)
        )
    }

    /// A web view that has finished loading the page, photos included.
    private static func loadedWebView(html: String) async -> WKWebView {
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 595, height: 842))
        let waiter = LoadWaiter()
        webView.navigationDelegate = waiter
        await withCheckedContinuation { continuation in
            waiter.continuation = continuation
            webView.loadHTMLString(html, baseURL: nil)
        }
        webView.navigationDelegate = nil
        return webView
    }

    /// The ingredients photo, or the pages of the ingredients PDF, as images.
    private static func ingredientImages(of recipe: Recipe) -> [Data] {
        switch recipe.ingredientsType {
        case .text:
            return []
        case .photo:
            return recipe.ingredientsImageData.flatMap { jpeg(from: $0, maxPixelSize: 1600) }.map { [$0] } ?? []
        case .pdf:
            guard let data = recipe.ingredientsPDFData, let pdf = PDFDocument(data: data) else { return [] }
            return (0..<min(pdf.pageCount, 4)).compactMap { index in
                pdf.page(at: index)?
                    .thumbnail(of: CGSize(width: 1200, height: 1600), for: .mediaBox)
                    .jpegData(compressionQuality: 0.8)
            }
        }
    }

    /// A smaller JPEG for the page; the full photo would make printing slow.
    private static func jpeg(from data: Data, maxPixelSize: CGFloat) -> Data? {
        ImageDownsampler.downsample(data, maxPixelSize: maxPixelSize)?.jpegData(compressionQuality: 0.8)
    }
}

/// Resumes once the web view has loaded the page, or given up on it.
private final class LoadWaiter: NSObject, WKNavigationDelegate {
    var continuation: CheckedContinuation<Void, Never>?

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        finish()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
        finish()
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: any Error
    ) {
        finish()
    }

    private func finish() {
        continuation?.resume()
        continuation = nil
    }
}
