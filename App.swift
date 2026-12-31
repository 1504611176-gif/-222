import SwiftUI
import SpriteKit
import UniformTypeIdentifiers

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
    @StateObject private var pack = ResourcePackManager.shared
    @State private var showingImporter = false
    @State private var showingAlert = false
    @State private var alertMessage = ""

    @State private var scene: GameScene = {
        let scene = GameScene(size: CGSize(width: iPhoneCanvas.width, height: iPhoneCanvas.height))
        scene.scaleMode = .aspectFit
        return scene
    }()

    var body: some View {
        ZStack(alignment: .topTrailing) {
            SpriteView(scene: scene)
                .ignoresSafeArea()

            VStack(alignment: .trailing, spacing: 8) {
                Button {
                    showingImporter = true
                } label: {
                    Label("导入 IMG 资源包", systemImage: "square.and.arrow.down")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(.black.opacity(0.72), in: Capsule())
                        .foregroundStyle(.white)
                }
                Text(pack.status)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.trailing)
                    .padding(8)
                    .background(.black.opacity(0.58), in: RoundedRectangle(cornerRadius: 8))
                    .frame(maxWidth: 280, alignment: .trailing)
            }
            .padding(.top, 18)
            .padding(.trailing, 18)
        }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.data], allowsMultipleSelection: false) { result in
            do {
                let urls = try result.get()
                guard let url = urls.first else { return }
                try pack.importPack(from: url)
                scene.reloadWithImportedResources()
            } catch {
                alertMessage = error.localizedDescription
                showingAlert = true
            }
        }
        .alert("资源包导入失败", isPresented: $showingAlert) {
            Button("好", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
}

enum iPhoneCanvas {
    static let width: CGFloat = 844
    static let height: CGFloat = 390
}
