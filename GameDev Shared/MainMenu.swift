//
//  GameMenu.swift
//  GameDev iOS
//
//  Created by Arsalan Wahid Asghar on 9/28/25.
//

import Foundation
import SpriteKit


class MainMenu: SKScene {
    
    
    
    override func didMove(to view: SKView) {
        let centerX = self.size.width/2
        let centerY = self.size.height/2
        let height = self.size.height
        
        let background = SKSpriteNode(imageNamed: "background")
        background.position = CGPoint(x: centerX, y: centerY)
        background.zPosition = 0
        self.addChild(background)
        
        let gameBy = SKLabelNode(fontNamed: "NotoSans-Bold")
        configureLabel(gameBy, "ASGHARONE", fontSize: 90, color: .white,
                       position: CGPoint(x: centerX, y: height * 0.78), zPosition: 1)
        
    
        let gameName1 = SKLabelNode(fontNamed: "NotoSans-Black")
        configureLabel(gameName1, "SOLO", fontSize: 250, color: .white,
                       position: CGPoint(x: centerX, y: height * 0.68), zPosition: 1)
        let gameName2 = SKLabelNode(fontNamed: "NotoSans-Black")
        configureLabel(gameName2, "MISSION", fontSize: 250, color: .white,
                       position: CGPoint(x: centerX, y: height * 0.58), zPosition: 1)
        
        
        let startGame = SKLabelNode(fontNamed: "NotoSans-Black")
        startGame.name = "StartGame"
        configureLabel(startGame, "Start Game", fontSize: 150, color: .white,
                       position: CGPoint(x: centerX, y: height * 0.4), zPosition: 1)
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            let touchedNodes = nodes(at: location)
            print("\(touchedNodes)")
            for node in touchedNodes {
                if node.name == "StartGame" {
                    let sceneToMove = GameScene(size: self.size)
                    sceneToMove.scaleMode = self.scaleMode
                    let myTransition = SKTransition.fade(withDuration: 0.5)
                    self.view?.presentScene(sceneToMove,transition: myTransition)
                }
            }
        }
    }
}

extension MainMenu {
    
    // Centralized label configuration helper
    private func configureLabel(
        _ label: SKLabelNode,
        _ text: String,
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
