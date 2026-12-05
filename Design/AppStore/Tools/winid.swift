// Prints the window number of the running FavoriteRecipes main window (for screencapture -l).
import CoreGraphics
let l = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]]
for w in l where (w["kCGWindowOwnerName"] as? String) == "FavoriteRecipes" && (w["kCGWindowLayer"] as? Int) == 0 {
  let b = w["kCGWindowBounds"] as! [String: Any]
  if (b["Width"] as! Double) > 600 { print(w["kCGWindowNumber"]!); break }
}
