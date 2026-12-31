import SpriteKit

/// First playable TankON iOS prototype. This is a small SpriteKit port,
/// not a complete recreation of the original Android game.
final class GameScene: SKScene {
    private var player: SKSpriteNode!
    private var hud: SKLabelNode!
    private var hp = 5
    private var score = 0
    private var lastSpawn: TimeInterval = 0
    private var lastShot: TimeInterval = 0
    private var gameOver = false

    override func didMove(to view: SKView) {
        scaleMode = .aspectFit
        backgroundColor = SKColor(red: 0.12, green: 0.19, blue: 0.15, alpha: 1)
        physicsWorld.gravity = .zero

        let bg = SKSpriteNode(texture: ResourcePackManager.shared.texture(named: "background1") ?? SKTexture(imageNamed: "background1"))
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bg.size = size
        bg.zPosition = -10
        addChild(bg)

        player = SKSpriteNode(texture: ResourcePackManager.shared.texture(named: "tank_cl_01") ?? SKTexture(imageNamed: "tank_cl_01"))
        player.name = "player"
        player.position = CGPoint(x: size.width / 2, y: size.height * 0.17)
        player.size = CGSize(width: 68, height: 82)
        player.zPosition = 5
        addChild(player)

        hud = SKLabelNode(fontNamed: "AvenirNext-Bold")
        hud.fontSize = 18
        hud.fontColor = .white
        hud.horizontalAlignmentMode = .left
        hud.verticalAlignmentMode = .center
        hud.position = CGPoint(x: 18, y: size.height - 30)
        hud.zPosition = 20
        addChild(hud)
        updateHUD()

        let hint = SKLabelNode(fontNamed: "AvenirNext-Medium")
        hint.text = "拖动坦克移动 · 自动射击 · 点击屏幕也可开火"
        hint.fontSize = 12
        hint.fontColor = .white
        hint.position = CGPoint(x: size.width / 2, y: 18)
        hint.zPosition = 20
        addChild(hint)
    }

    private func updateHUD() {
        hud.text = "基地耐久 \(hp)    击毁 \(score)"
    }

    override func update(_ currentTime: TimeInterval) {
        guard !gameOver else { return }
        if lastSpawn == 0 { lastSpawn = currentTime }
        if lastShot == 0 { lastShot = currentTime }

        if currentTime - lastSpawn >= 1.7 {
            lastSpawn = currentTime
            spawnEnemy()
        }
        if currentTime - lastShot >= 0.38 {
            lastShot = currentTime
            fire()
        }
        checkBulletCollisions()
    }

    private func spawnEnemy() {
        let enemy = SKSpriteNode(texture: ResourcePackManager.shared.texture(named: "tank_cl_saigak_01") ?? SKTexture(imageNamed: "tank_cl_saigak_01"))
        enemy.name = "enemy"
        enemy.size = CGSize(width: 52, height: 64)
        let maxX = max(36, size.width - 36)
        enemy.position = CGPoint(x: CGFloat.random(in: 36...maxX), y: size.height + 45)
        enemy.zPosition = 4
        addChild(enemy)
        enemy.run(.moveTo(y: -40, duration: 8.5)) { [weak self, weak enemy] in
            guard let self, let enemy, enemy.parent != nil, !self.gameOver else { return }
            enemy.removeFromParent()
            self.hp -= 1
            self.updateHUD()
            if self.hp <= 0 { self.showGameOver() }
        }
    }

    private func fire() {
        guard !gameOver else { return }
        let bullet = SKShapeNode(circleOfRadius: 5)
        bullet.fillColor = .yellow
        bullet.strokeColor = .orange
        bullet.position = CGPoint(x: player.position.x, y: player.position.y + 43)
        bullet.zPosition = 8
        bullet.name = "bullet"
        addChild(bullet)
        bullet.run(.sequence([
            .moveBy(x: 0, y: size.height + 80, duration: 0.85),
            .removeFromParent()
        ]))
    }

    private func checkBulletCollisions() {
        let bullets = children.filter { $0.name == "bullet" }
        let enemies = children.filter { $0.name == "enemy" }
        for bullet in bullets {
            guard let bulletNode = bullet as? SKNode else { continue }
            for enemyNode in enemies {
                guard let enemy = enemyNode as? SKSpriteNode, enemy.parent != nil else { continue }
                if enemy.frame.insetBy(dx: -8, dy: -8).contains(bulletNode.position) {
                    enemy.removeAllActions()
                    enemy.removeFromParent()
                    bulletNode.removeFromParent()
                    score += 1
                    updateHUD()
                    break
                }
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        movePlayer(to: touches.first?.location(in: self).x)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if gameOver {
            restartScene()
            return
        }
        movePlayer(to: touch.location(in: self).x)
        fire()
    }

    private func movePlayer(to x: CGFloat?) {
        guard let x, !gameOver else { return }
        player.position.x = min(max(38, x), size.width - 38)
    }

    private func showGameOver() {
        guard !gameOver else { return }
        gameOver = true
        let overlay = SKSpriteNode(color: SKColor.black.withAlphaComponent(0.72), size: size)
        overlay.name = "gameover-overlay"
        overlay.zPosition = 90
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(overlay)

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.name = "gameover"
        label.text = "基地失守"
        label.fontSize = 30
        label.fontColor = .white
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 + 12)
        label.zPosition = 100
        addChild(label)

        let retry = SKLabelNode(fontNamed: "AvenirNext-Medium")
        retry.text = "点击屏幕重新开始"
        retry.fontSize = 16
        retry.fontColor = .white
        retry.position = CGPoint(x: size.width / 2, y: size.height / 2 - 28)
        retry.zPosition = 100
        addChild(retry)
    }

    func reloadWithImportedResources() {
        let newScene = GameScene(size: size)
        newScene.scaleMode = .aspectFit
        view?.presentScene(newScene, transition: .fade(withDuration: 0.25))
    }

    private func restartScene() {
        let newScene = GameScene(size: size)
        newScene.scaleMode = .aspectFit
        view?.presentScene(newScene, transition: .fade(withDuration: 0.25))
    }
}
