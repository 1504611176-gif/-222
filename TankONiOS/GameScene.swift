import SpriteKit

final class GameScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.10, blue: 0.12, alpha: 1)
        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "TankON — iOS port in progress"
        title.fontSize = 25
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height / 2 + 18)
        addChild(title)

        let note = SKLabelNode(fontNamed: "AvenirNext-Regular")
        note.text = "Assets and Android reference sources are included; gameplay port is not complete."
        note.fontSize = 13
        note.fontColor = .lightGray
        note.position = CGPoint(x: size.width / 2, y: size.height / 2 - 18)
        addChild(note)
    }
}
