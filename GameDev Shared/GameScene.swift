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
    let gameArea: CGRect
    //To avoid assets from leaving the screen based on difference devices need to defined a game area and can use custom rects that have the size of the screen ?? Dynamic - I dont want Fixed
    
    override init(size: CGSize) {
        // Define a target aspect ratio (e.g., 16:9) and compute a playable game area within the scene size
        let targetAspect: CGFloat = 16.0/9.0
        let currentAspect = size.width / size.height
        if currentAspect > targetAspect {
            // Scene is wider than target: pillarbox left/right
            let playableWidth = size.height * targetAspect
            let margin = (size.width - playableWidth) / 2
            gameArea = CGRect(x: margin, y: 0, width: playableWidth, height: size.height)
        } else {
            // Scene is taller than target: letterbox top/bottom
            let playableHeight = size.width / targetAspect
            let margin = (size.height - playableHeight) / 2
            gameArea = CGRect(x: 0, y: margin, width: size.width, height: playableHeight)
        }
        super.init(size: size)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        
        
        loadBackground()
        loadPlayer()
        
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
        player.zPosition = 2
        self.addChild(player)
    }
    
    //Experiment with firing bullets in loops, 3 bullets , different combinations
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

