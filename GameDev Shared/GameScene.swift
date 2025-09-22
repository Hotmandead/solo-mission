//
//  GameScene.swift
//  GameDev Shared
//
//  Created by Arsalan Wahid Asghar on 9/20/25.
//

import SpriteKit

class GameScene: SKScene {
    
    let background = SKSpriteNode(imageNamed: "background")
    let player = SKSpriteNode(imageNamed: "playerShip")
    let bulletSound = SKAction.playSoundFileNamed("laser", waitForCompletion: false)
//    let enemyShipSound = SKAction.playSoundFileNamed("flybys", waitForCompletion: false)
    
    let gameArea: CGRect
    
    // Helper functions
    func random() -> CGFloat {
        return CGFloat.random(in: 0...1)
    }
    
    func random(min: CGFloat, max: CGFloat) -> CGFloat {
        return CGFloat.random(in: min...max)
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
        loadBackground()
        loadPlayer()
        startNewlevel()
    }
    
    func startNewlevel() {
        let spawn = SKAction.run(spawnEnemy)
        let wait = SKAction.wait(forDuration: 1)
        let spawnSequence = SKAction.sequence([spawn,wait])
        let spawnLoop = SKAction.repeatForever(spawnSequence)
        self.run(spawnLoop)
    }
    

    func loadBackground() {
        background.size = self.size
        background.position = CGPoint(x: self.size.width/2, y: self.size.height/2) // gives center
        //Layering of objects
        background.zPosition = 0
        self.addChild(background)
    }
    
    func loadPlayer() {
        
        player.setScale(1.0)
        player.position = CGPoint(x: self.size.width/2, y: self.size.height * 0.2)
        print("1. Player Starting Position: X:\(player.position.x) | Y:\(player.position.y)")
        player.zPosition = 2
        self.addChild(player)
    }
    
    // TODO: Experiment with firing bullets in loops, 3 bullets , different combinations
    func fireBullet() {
        let bullet = SKSpriteNode(imageNamed: "bullet")
        bullet.setScale(1)
        bullet.position = player.position
        bullet.zPosition = 1
        self.addChild(bullet)
        
        let moveBullet = SKAction.moveTo(y: self.size.height + bullet.size.height, duration: 1)
        let deleteBullet = SKAction.removeFromParent()
        let bulletSequence = SKAction.sequence([bulletSound,moveBullet,deleteBullet])
        bullet.run(bulletSequence)
        
    }
    
    
    func spawnEnemy() {
        //The enemy is going to spawn from a random position
        let randomXStart = random(min: gameArea.minX, max: gameArea.maxX)
        let randomXEnd = random(min: gameArea.minX, max: gameArea.maxX)
        let startPoint = CGPoint(x: randomXStart, y: self.size.height * 1.2)
        //The enemy is going to move to random postion down the screen
        let endPoint = CGPoint(x: randomXEnd, y: -self.size.height * 0.2)
        
        let enemyShip = SKSpriteNode(imageNamed: "enemyShip")
        enemyShip.setScale(1)
        enemyShip.position = startPoint
        enemyShip.zPosition = 2
        self.addChild(enemyShip)
        let moveEnemy = SKAction.move(to: endPoint, duration: 1.5)
        let deleteEnemy = SKAction.removeFromParent()
        
        let enemySequence = SKAction.sequence([moveEnemy,deleteEnemy])
        enemyShip.run(enemySequence)
        
//    TODO: I dont understand the math concept
        let dx = endPoint.x - startPoint.x
        let dy = endPoint.y - startPoint.y
        let amountToRotate = atan2(dy, dx)
        enemyShip.zRotation = amountToRotate
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        fireBullet()
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            let prevLocation = touch.previousLocation(in: self)
            let amountDragged = location.x - prevLocation.x
            player.position.x += amountDragged
            
            // Clamp horizontally within the game area
            if player.position.x > gameArea.maxX - player.size.width / 2 {
                player.position.x = gameArea.maxX - player.size.width / 2
            }
            
            if player.position.x < gameArea.minX + player.size.width / 2 {
                player.position.x = gameArea.minX + player.size.width / 2
            }
        }
    }
    
    
}

