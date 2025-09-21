//
//  GameScene.swift
//  GameDev Shared
//
//  Created by Arsalan Wahid Asghar on 9/20/25.
//

import SpriteKit

class GameScene: SKScene {
    
    let loadButton = SKShapeNode(rectOf: CGSize(width: 200, height: 50),cornerRadius: 10)
    
    let player = SKSpriteNode(imageNamed: "playerShip")
    
    override func didMove(to view: SKView) {
        LoadButton()
        loadBackground()
        loadPlayer()
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else {return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)
        
        for node in touchedNodes {
            if node.name == "loadButton" {
                // Add a visual feedback (like a scale down effect)
                if let parent = player.parent {
                    player.removeFromParent()
                }
                            let scaleDown = SKAction.scale(to: 0.9, duration: 0.1)
                            let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
                            let sequence = SKAction.sequence([scaleDown, scaleUp])
                            loadButton.run(sequence)
            }
        }
    }
    
    func LoadButton() {
        loadButton.zPosition = 1
        loadButton.position = CGPoint(x: frame.midX, y: frame.midY)
        loadButton.name = "loadButton"
        
        let buttonLabel = SKLabelNode(text: "Start Game")
              buttonLabel.fontName = "AvenirNext-Bold"
              buttonLabel.fontSize = 24
              buttonLabel.fontColor = .white
              buttonLabel.position = CGPoint(x: 0, y: -buttonLabel.frame.size.height/2) // Center the label
        loadButton.addChild(buttonLabel)
        
        self.addChild(loadButton)
    }
    
    
    func loadBackground() {
        let background = SKSpriteNode(imageNamed: "background")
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
    
    
}
