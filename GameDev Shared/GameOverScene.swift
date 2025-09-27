//
//  GameOverScene.swift
//  GameDev iOS
//
//  Created by Arsalan Wahid Asghar on 9/27/25.
//

import Foundation
import SpriteKit

class GameOverScene: SKScene {
    let restartLabel = SKLabelNode(fontNamed: "NotoSans-Medium")
    let background = SKSpriteNode(imageNamed: "background")
    
    func loadBackground() {
        background.size = self.size
        background.position = CGPoint(x: self.size.width/2, y: self.size.height/2) // gives center
        //Layering of objects
        background.zPosition = 0
        self.addChild(background)
        
        let gameOverLabel = SKLabelNode(fontNamed: "NotoSans-Black")
        gameOverLabel.text = "Game Over"
        gameOverLabel.fontSize = 200
        gameOverLabel.fontColor = .white
        gameOverLabel.position = CGPoint(x: self.size.width * 0.5, y: self.size.height * 0.7)
        gameOverLabel.zPosition = 1
        self.addChild(gameOverLabel)
        
        let scoreLabel = SKLabelNode(fontNamed: "NotoSans-Medium")
        scoreLabel.text = "Score: \(gameScore)"
        scoreLabel.fontSize = 125
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: self.size.width/2, y: self.size.height * 0.55)
        scoreLabel.zPosition = 1
        self.addChild(scoreLabel)
        
        let defaults = UserDefaults()
        var highScore = defaults.integer(forKey: "highScoreSaved")
        if gameScore > highScore {
            highScore = gameScore
            defaults.set(highScore, forKey: "highScoreSaved")
        }
        
        let highScoreLabel = SKLabelNode(fontNamed: "NotoSans-Medium")
        highScoreLabel.text = "High Score: \(highScore)"
        highScoreLabel.fontSize = 125
        highScoreLabel.fontColor = .white
        highScoreLabel.position = CGPoint(x: self.size.width/2, y: self.size.height * 0.45)
        highScoreLabel.zPosition = 1
        self.addChild(highScoreLabel)
        
        restartLabel.text = "Restart"
        restartLabel.fontSize = 90
        restartLabel.fontColor = .white
        restartLabel.position = CGPoint(x: self.size.width/2, y: self.size.height * 0.30)
        restartLabel.zPosition = 1
        self.addChild(restartLabel)
    }
    
    override func didMove(to view: SKView) {
        loadBackground()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let touch = touch.location(in: self)
            if restartLabel.contains(touch) {
                let sceneMoveTo = GameScene(size: self.size)
                sceneMoveTo.scaleMode = self.scaleMode
                let myTransition = SKTransition.fade(withDuration: 0.5)
                self.view?.presentScene(sceneMoveTo,transition: myTransition)
            }
        }
    }
    
    
}
