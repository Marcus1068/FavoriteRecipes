// Prints the window number of a running FavoriteRecipes window (for screencapture -l).
// Without an argument: the frontmost window wider than 600 pt (the main window).
// With a width: the window of exactly that width, e.g. 1000 for the cooking window.
import CoreGraphics
let width = CommandLine.arguments.dropFirst().first.flatMap(Double.init)
let l = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]]
for w in l where (w["kCGWindowOwnerName"] as? String) == "FavoriteRecipes" && (w["kCGWindowLayer"] as? Int) == 0 {
  let b = w["kCGWindowBounds"] as! [String: Any]
  let w0 = b["Width"] as! Double
  if width.map({ w0 == $0 }) ?? (w0 > 600) { print(w["kCGWindowNumber"]!); break }
}
