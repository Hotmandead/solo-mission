//
//  GameScene.swift
//  GameDev Shared
//
//  Created by Arsalan Wahid Asghar on 9/20/25.
//

import SpriteKit

class GameScene: SKScene {
    
    let loadButton = SKShapeNode(rectOf: CGSize(width: 200, height: 50),cornerRadius: 10)
    let background = SKSpriteNode(imageNamed: "background")
    let player = SKSpriteNode(imageNamed: "playerShip")
    let bulletSound = SKAction.playSoundFileNamed("laser", waitForCompletion: false)
    
    
    
    
    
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
        
        let moveBullet = SKAction.moveTo(y: self.size.height, duration: 1)
        let deleteBullet = SKAction.removeFromParent()
        let bulletSequence = SKAction.sequence([bulletSound,moveBullet,deleteBullet])
        bullet.run(bulletSequence)
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touches = touches.first else { return }
        fireBullet()
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            let prevLocation = touch.previousLocation(in: self)
            let amountDragged = location.x - prevLocation.x
            player.position.x += amountDragged
        }
    }
    
    
}
