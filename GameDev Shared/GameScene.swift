//
//  GameScene.swift
//  GameDev Shared
//
//  Created by Arsalan Wahid Asghar on 9/20/25.
//

import SpriteKit

var gameScore = 0

class GameScene: SKScene,SKPhysicsContactDelegate {
    
    var levelNumber = 0
    
    var livesNumber = 3
    
    let scoreLabel = SKLabelNode(fontNamed: "NotoSans-Medium")
    let liveslabel = SKLabelNode(fontNamed: "NotoSans-Medium")
    let tapToStartLabel = SKLabelNode(fontNamed: "NotoSans-Black")
    let levelNumberLabel = SKLabelNode(fontNamed: "NotoSans-Medium")
    
    let player = SKSpriteNode(imageNamed: "playerShip")
    let bulletSound = SKAction.playSoundFileNamed("laser", waitForCompletion: false)
    let gameArea: CGRect
    
    // This is one possible way to maintain game states || user defaults
    enum gameState {
        case preGame
        case inGame
        case afterGame
    }
    
    var currentGameState = gameState.preGame
    
    //This is called it mask
    struct PhysicsCategories {
        static let None: UInt32   = 0
        static let Player: UInt32 = 0x1 << 0
        static let Bullet: UInt32 = 0x1 << 1
        static let Enemy: UInt32  = 0x1 << 2
    }
    
    
    override init(size: CGSize) {
        // Choose a target aspect per device family (iPhone ≈ 16:9, iPad ≈ 4:3)
        let targetAspect: CGFloat = {
            #if os(iOS)
            switch UIDevice.current.userInterfaceIdiom {
            case .pad:
                return 4.0/3.0
            default:
                return 16.0/9.0
            }
            #else
            // Fallback for other platforms
            return 16.0/9.0
            #endif
        }()

        // Compute the largest rectangle of the target aspect that fits inside the scene
        let playableWidth  = min(size.width,  size.height * targetAspect)
        let playableHeight = min(size.height, size.width  / targetAspect)

        // Center the playable area in the scene
        let originX = (size.width  - playableWidth)  / 2
        let originY = (size.height - playableHeight) / 2

        gameArea = CGRect(x: originX, y: originY, width: playableWidth, height: playableHeight)
        super.init(size: size)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        gameScore = 0
        self.physicsWorld.contactDelegate = self
        gScoreLabel()
        gLivesLabel()
        gLevelNumberLabel()
        loadBackground()
        loadPlayer()
        gTapToStartLabel()

    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if currentGameState == .preGame {
            StartGame()
        }
        
        else if currentGameState == .inGame {
            fireBullet()
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            let prevLocation = touch.previousLocation(in: self)
            let xDragged = location.x - prevLocation.x
//            let yDragged = location.y - prevLocation.y
            
            if currentGameState == .inGame {
                player.position.x += xDragged
//                player.position.y += yDragged
            }
           
            // Clamp horizontally within the game area
            if player.position.x > gameArea.maxX - player.size.width / 2 {
                player.position.x = gameArea.maxX - player.size.width / 2
            }
            
            if player.position.x < gameArea.minX + player.size.width / 2 {
                player.position.x = gameArea.minX + player.size.width / 2
            }
        }
    }
    
    var lastUpdateTime:TimeInterval = 0
    var deltaFrameTime:TimeInterval = 0
    var amountToMovePerSecond: CGFloat = 600.0
    
    // TODO: Watch video 6 again and study this code in detail later on
    // Runs FPS part of the game loop perframe
    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
        }else {
            deltaFrameTime = currentTime - lastUpdateTime
            lastUpdateTime = currentTime
        }
        let amountToMoveBackground = amountToMovePerSecond * CGFloat(deltaFrameTime)
        self.enumerateChildNodes(withName: "Background") {
            background, stop in
            if self.currentGameState == .inGame {
                background.position.y -= amountToMoveBackground
            }
            if background.position.y < -self.size.height {
                background.position.y += self.size.height * 2
            }
        }
    }
    
    
    
    func didBegin(_ contact: SKPhysicsContact) {
        var body1 = SKPhysicsBody()
        var body2 = SKPhysicsBody()
        
        //Which Ever has the lowest categoy number assign it to body 1
        if contact.bodyA.categoryBitMask < contact.bodyB.categoryBitMask {
            body1 = contact.bodyA
            body2 = contact.bodyB
        } else {
            body1 = contact.bodyB
            body2 = contact.bodyA
        }
        
        if body1.categoryBitMask == PhysicsCategories.Player && body2.categoryBitMask == PhysicsCategories.Enemy {
            //If the player has hit the enemy
            if body1.node != nil {
                spawnExplosion(spawnPosition: body1.node!.position)
            }
            
            if body2.node != nil {
                spawnExplosion(spawnPosition: body2.node!.position)
            }
            
            body1.node?.removeFromParent()
            body2.node?.removeFromParent()
            livesNumber = 0
            liveslabel.text = "Lives: \(livesNumber)"
            runGameOver()
           
        }
        
        if body1.categoryBitMask == PhysicsCategories.Bullet && body2.categoryBitMask == PhysicsCategories.Enemy && (body2.node?.position.y)! < self.size.height {
            
            addScore()
            //Bullet hits enemy
            if body2.node != nil {
                spawnExplosion(spawnPosition: body2.node!.position)
            }
            body1.node?.removeFromParent()
            body2.node?.removeFromParent()
        }
        
    }
   
    func StartGame() {
        currentGameState = .inGame
        let fadeOut = SKAction.fadeOut(withDuration: 0.5)
        let delete = SKAction.removeFromParent()
        let sequence = SKAction.sequence([fadeOut,delete])
        tapToStartLabel.run(sequence)
        let moveShipOnScreen = SKAction.moveTo(y: self.size.height * 0.2, duration: 0.5)
        let startLevelAction = SKAction.run(startNewlevel)
        let startGameSequence = SKAction.sequence([moveShipOnScreen,startLevelAction])
        player.run(startGameSequence)
    }
    
    func runGameOver() {
        currentGameState = gameState.afterGame
        
        self.removeAllActions()
        self.enumerateChildNodes(withName: "Bullet") {
            bullet, stop in
            bullet.removeAllActions()
        }
        self.enumerateChildNodes(withName: "Enemy") {
            enemy, stop in
            enemy.removeAllActions()
        }
        
        let changeSceneAction = SKAction.run(changeScene)
        let waitToChangeScene = SKAction.wait(forDuration: 1)
        let changeSceneSequence = SKAction.sequence([waitToChangeScene,changeSceneAction])
        self.run(changeSceneSequence)
    }
    
    func changeScene () {
        let sceneMoveTo = GameOverScene(size: self.size)
        sceneMoveTo.scaleMode = self.scaleMode
        let myTransition = SKTransition.fade(withDuration: 0.5)
        self.view?.presentScene(sceneMoveTo,transition: myTransition)
    }
    
    func spawnExplosion(spawnPosition: CGPoint){
        let explosion = SKSpriteNode(imageNamed: "explosion")
        explosion.position = spawnPosition
        explosion.zPosition = 3
        self.addChild(explosion)
        
        let scaleIn = SKAction.scale(by: 1, duration: 0.1)
        let fadeOut = SKAction.fadeOut(withDuration: 0.1)
        let delete = SKAction.removeFromParent()
        let explosionSequence = SKAction.sequence([scaleIn,fadeOut,delete])
        explosion.run(explosionSequence)
    }

    func loadBackground() {
        
        for i in 0...1 {
            let background = SKSpriteNode(imageNamed: "background")
            background.name = "Background"
            background.size = self.size
            background.anchorPoint = CGPoint(x: 0.5, y: 0)
            background.position = CGPoint(x: self.size.width/2, y: self.size.height * CGFloat(i)) // gives center
            //Layering of objects
            background.zPosition = 0
            self.addChild(background)
        }
    }
    
    func loadPlayer() {
        
        player.setScale(1.0)
        player.position = CGPoint(x: self.size.width/2, y:  0 - player.size.height) // Player Starts at the bottom of the screen
        print("1. Player Starting Position: X:\(player.position.x) | Y:\(player.position.y)")
        player.zPosition = 2
        player.physicsBody = SKPhysicsBody(rectangleOf: player.size)
        player.physicsBody?.affectedByGravity = false
        player.physicsBody!.categoryBitMask = PhysicsCategories.Player
        self.addChild(player)
    }
    
    // TODO: Experiment with firing bullets in loops, 3 bullets , different combinations
    func fireBullet() {
        let bullet = SKSpriteNode(imageNamed: "bullet")
        bullet.name = "Bullet"
        bullet.setScale(1)
        bullet.position = player.position
        bullet.zPosition = 1
        bullet.physicsBody = SKPhysicsBody(rectangleOf: bullet.size)
        bullet.physicsBody?.affectedByGravity = false
        bullet.physicsBody!.categoryBitMask = PhysicsCategories.Bullet
        bullet.physicsBody!.collisionBitMask = PhysicsCategories.None
        bullet.physicsBody!.contactTestBitMask = PhysicsCategories.Enemy
        self.addChild(bullet)
        
        let moveBullet = SKAction.moveTo(y: self.size.height + bullet.size.height, duration: 1)
        let deleteBullet = SKAction.removeFromParent()
        let bulletSequence = SKAction.sequence([bulletSound,moveBullet,deleteBullet])
        if currentGameState == .inGame {
            bullet.run(bulletSequence)
        }
        
        
    }
    
    
    func spawnEnemy() {
        //The enemy is going to spawn from a random position
        let randomXStart = random(min: gameArea.minX, max: gameArea.maxX)
        let randomXEnd = random(min: gameArea.minX, max: gameArea.maxX)
        let startPoint = CGPoint(x: randomXStart, y: self.size.height * 1.2)
        //The enemy is going to move to random postion down the screen
        let endPoint = CGPoint(x: randomXEnd, y: -self.size.height * 0.2)
        
        let enemy = SKSpriteNode(imageNamed: "enemyShip")
        enemy.name = "Enemy"
        enemy.setScale(1)
        enemy.position = startPoint
        enemy.zPosition = 2
        enemy.physicsBody = SKPhysicsBody(rectangleOf: enemy.size)
        enemy.physicsBody?.affectedByGravity = false
        enemy.physicsBody?.categoryBitMask = PhysicsCategories.Enemy
        enemy.physicsBody?.collisionBitMask = PhysicsCategories.None
        enemy.physicsBody?.contactTestBitMask = PhysicsCategories.Player | PhysicsCategories.Bullet
        
        
        self.addChild(enemy)
        let moveEnemy = SKAction.move(to: endPoint, duration: 1.5)
        let deleteEnemy = SKAction.removeFromParent()
        let loseALife = SKAction.run(loseLife)
        let enemySequence = SKAction.sequence([moveEnemy,deleteEnemy,loseALife])
        if currentGameState == .inGame {
            enemy.run(enemySequence)
        }
        
        // TODO: I dont understand the math concept
        let dx = endPoint.x - startPoint.x
        let dy = endPoint.y - startPoint.y
        let amountToRotate = atan2(dy, dx)
        enemy.zRotation = amountToRotate
    }
    
    
    func startNewlevel() {
        levelNumber += 1
        levelNumberLabel.text = "Level: \(levelNumber)"
        // TODO: Study this code and other posibilities
        if self.action(forKey: "spawningEnemies") != nil {
            self.removeAction(forKey: "spawningEnemies")
        }
        
        var levelDuration = TimeInterval()
        
        switch levelNumber {
        case 1: levelDuration = 2
        case 2: levelDuration = 1.7
        case 3: levelDuration = 1.4
        case 4: levelDuration = 1.1
        case 5: levelDuration = 0.8
        default:
            levelDuration = 0.5
            print("cannot find level info")
        }
        print("Level: \(levelNumber)-Speed \(levelDuration)")
        let spawn = SKAction.run(spawnEnemy)
        let wait = SKAction.wait(forDuration: levelDuration)
        let spawnSequence = SKAction.sequence([spawn,wait])
        let spawnLoop = SKAction.repeatForever(spawnSequence)
        self.run(spawnLoop,withKey: "spawningEnemies")
    }
    
    func addScore() {
        gameScore += 1
        scoreLabel.text = "Score: \(gameScore)"

        if gameScore == 5 || gameScore == 10 || gameScore == 15{
            startNewlevel()
        }
    }
    
    func loseLife() {
        livesNumber -= 1
        liveslabel.text = "Lives: \(livesNumber)"
        let scaleUp = SKAction.scale(by: 1.5, duration: 0.2)
        let scaleDown = SKAction.scale(by: 1.0/1.5, duration: 0.2)
        let scaleSequence = SKAction.sequence([scaleUp,scaleDown])
        liveslabel.run(scaleSequence)
        
        if livesNumber == 0 {
            runGameOver()
        }
    }
    
    // Helper functions
    func random() -> CGFloat {
        return CGFloat.random(in: 0...1)
    }
    
    func random(min: CGFloat, max: CGFloat) -> CGFloat {
        return CGFloat.random(in: min...max)
    }
}

extension GameScene {
    
    func gLevelNumberLabel() {
        configureLabel(
            levelNumberLabel,
            text: "level: \(levelNumber)",
            fontSize: 70,
            color: .white,
            position: CGPoint(x: self.size.width / 2, y: self.size.height * 0.9),
            zPosition: 100)
    }
 
    func gTapToStartLabel () {
        configureLabel(tapToStartLabel,
                       text: "Tap To Start",
                       fontSize: 150,
                       color: .white,
                       position: CGPoint(x: self.size.width/2, y: self.size.height/2),
                       zPosition: 100)
        tapToStartLabel.alpha = 0
        let fadeIn = SKAction.fadeIn(withDuration: 0.3)
        tapToStartLabel.run(fadeIn)
        
    }
    
    func gScoreLabel() {
        configureLabel(scoreLabel,
                       text: "Score: 0",
                       fontSize: 70, color: .white,
                       position: CGPoint(x: self.size.width * 0.05, y: self.size.height + scoreLabel.frame.size.height),
                       zPosition: 100,
                       horizontalAlignment:.left)
        let moveToScreen = SKAction.moveTo(y: self.size.height * 0.9, duration: 0.5)
        scoreLabel.run(moveToScreen)
    }
    
    func gLivesLabel() {
        configureLabel(liveslabel,
                       text: "Lives: \(livesNumber)",
                       fontSize: 70, color: .white,
                       position: CGPoint(x: self.size.width * 0.95, y: self.size.height + liveslabel.frame.size.height),
                       zPosition: 100,
                       horizontalAlignment:.right)
        let moveToScreen = SKAction.moveTo(y: self.size.height * 0.9, duration: 0.5)
        liveslabel.run(moveToScreen)
    }
    
    
    
    // Centralized label configuration helper
    private func configureLabel(
        _ label: SKLabelNode,
        text: String,
        fontSize: CGFloat,
        color: SKColor,
        position: CGPoint,
        zPosition: CGFloat,
        horizontalAlignment: SKLabelHorizontalAlignmentMode? = nil
    ) {
        label.text = text
        label.fontSize = fontSize
        label.fontColor = color
        label.position = position
        label.zPosition = zPosition
        if let alignment = horizontalAlignment {
            label.horizontalAlignmentMode = alignment
        }
        if label.parent == nil {
            self.addChild(label)
        }
    }
}
