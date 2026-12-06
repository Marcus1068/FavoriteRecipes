import CoreGraphics
import Testing
@testable import FavoriteRecipes

/// The cooking animation shrinks to the room below the step and is left out when it can't fit.
struct CookingAnimationLayoutTests {
    @Test func usesThePreferredSizeWhenThereIsRoom() {
        #expect(CookingAnimationLayout.sceneSize(preferred: 190, availableHeight: 600) == 190)
    }

    @Test func neverGrowsBeyondTheMaximum() {
        let size = CookingAnimationLayout.sceneSize(preferred: 400, availableHeight: 2000)
        #expect(size == CookingAnimationLayout.maximumSize)
    }

    @Test func shrinksToTheRoomLeft() {
        #expect(CookingAnimationLayout.sceneSize(preferred: 190, availableHeight: 130) == 100)
    }

    @Test func isLeftOutWhenTooLittleRoomIsLeft() {
        #expect(CookingAnimationLayout.sceneSize(preferred: 190, availableHeight: 80) == nil)
        #expect(CookingAnimationLayout.sceneSize(preferred: 190, availableHeight: -20) == nil)
    }
}
