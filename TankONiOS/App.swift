import SwiftUI
import SpriteKit

@main
struct TankONiOSApp: App {
    var body: some Scene {
        WindowGroup {
            GameHostView()
                .ignoresSafeArea()
                .statusBarHidden()
        }
    }
}

struct GameHostView: View {
    private var scene: SKScene {
        let scene = GameScene(size: CGSize(width:  iPhoneCanvas.width, height: iPhoneCanvas.height))
        scene.scaleMode = .aspectFit
        return scene
    }
    var body: some View { SpriteView(scene: scene).ignoresSafeArea() }
}

enum iPhoneCanvas {
    static let width: CGFloat = 844
    static let height: CGFloat = 390
}
