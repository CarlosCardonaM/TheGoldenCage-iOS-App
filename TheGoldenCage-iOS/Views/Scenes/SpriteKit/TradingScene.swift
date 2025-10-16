//
//  TradingScene.swift
//  TheGoldenCage-iOS
//
//  Created by Carlos Cardona on 16/10/25.
//

import SpriteKit
import SwiftUI

/// Main trading scene for market visualization
/// Designed for landscape orientation with logical resolution 1920x1080
class TradingScene: SKScene {
    
    // MARK: - Scene Configuration
    static let logicalWidth: CGFloat = 1920
    static let logicalHeight: CGFloat = 1080
    
    // MARK: - Node Containers
    private var backgroundNode: SKNode!
    private var graphNode: SKNode!
    private var hudNode: SKNode!
    
    // MARK: - Graph Components
    private var priceLine: SKShapeNode!
    private var priceMarker: SKShapeNode!
    private var gridLines: [SKShapeNode] = []
    private var priceLabels: [SKLabelNode] = []
    
    // MARK: - Animation Properties
    private var lastPriceRange: (min: Double, max: Double)?
    private var isAnimatingScale: Bool = false
    
    // MARK: - Scene Setup
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        setupScene()
    }
    
    private func setupScene() {
        // Scene configuration for landscape
        backgroundColor = SKColor.black
        scaleMode = .aspectFill
        
        // Create node containers (empty for now, will be populated in future tasks)
        setupNodeContainers()
        setupPlaceholderContent()
    }
    
    /// Creates empty node containers for future content
    private func setupNodeContainers() {
        // Background container (for background graphics, grid, etc.)
        backgroundNode = SKNode()
        backgroundNode.name = "background"
        addChild(backgroundNode)
        
        // Graph container (for ticker visualization, charts, etc.)
        graphNode = SKNode()
        graphNode.name = "graph"
        addChild(graphNode)
        
        // HUD container (for game UI elements)
        hudNode = SKNode()
        hudNode.name = "hud"
        addChild(hudNode)
        
        // Create persistent graph components
        setupGraphComponents()
    }
    
    /// Creates persistent graph components
    private func setupGraphComponents() {
        // Price line (will be updated incrementally)
        priceLine = SKShapeNode()
        priceLine.name = "priceLine"
        priceLine.strokeColor = SKColor.green
        priceLine.lineWidth = 2
        priceLine.fillColor = SKColor.clear
        graphNode.addChild(priceLine)
        
        // Price marker (last price indicator)
        priceMarker = SKShapeNode(circleOfRadius: 6)
        priceMarker.name = "priceMarker"
        priceMarker.fillColor = SKColor.green
        priceMarker.strokeColor = SKColor.white
        priceMarker.lineWidth = 2
        priceMarker.zPosition = 10
        graphNode.addChild(priceMarker)
        
        // Create grid lines (will be repositioned when scaling)
        setupGridLines()
    }
    
    /// Creates grid lines for price reference
    private func setupGridLines() {
        // Horizontal grid lines (price levels)
        for i in 0..<5 {
            let line = SKShapeNode()
            line.name = "gridLine_h_\(i)"
            line.strokeColor = SKColor.gray.withAlphaComponent(0.3)
            line.lineWidth = 1
            backgroundNode.addChild(line)
            gridLines.append(line)
        }
        
        // Vertical grid lines (time markers)
        for i in 0..<10 {
            let line = SKShapeNode()
            line.name = "gridLine_v_\(i)"
            line.strokeColor = SKColor.gray.withAlphaComponent(0.2)
            line.lineWidth = 1
            backgroundNode.addChild(line)
            gridLines.append(line)
        }
    }
    
    /// Sets up placeholder content to confirm scale and framerate
    private func setupPlaceholderContent() {
        // Grid lines to confirm resolution and scale
        setupPlaceholderGrid()
        
        // Center indicator
        setupCenterIndicator()
        
        // Frame rate indicator (debug)
        setupFramerateIndicator()
    }
    
    /// Creates a subtle grid to confirm scale and resolution
    private func setupPlaceholderGrid() {
        let gridSpacing: CGFloat = 100
        
        // Vertical lines
        for x in stride(from: 0, through: size.width, by: gridSpacing) {
            let line = SKShapeNode()
            let path = CGMutablePath()
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: size.height))
            line.path = path
            line.strokeColor = SKColor.gray.withAlphaComponent(0.3)
            line.lineWidth = 1
            backgroundNode.addChild(line)
        }
        
        // Horizontal lines
        for y in stride(from: 0, through: size.height, by: gridSpacing) {
            let line = SKShapeNode()
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))
            line.path = path
            line.strokeColor = SKColor.gray.withAlphaComponent(0.3)
            line.lineWidth = 1
            backgroundNode.addChild(line)
        }
    }
    
    /// Creates center indicator to confirm scene positioning
    private func setupCenterIndicator() {
        let centerX = size.width / 2
        let centerY = size.height / 2
        
        // Center cross
        let crossSize: CGFloat = 50
        
        // Horizontal line
        let hLine = SKShapeNode()
        let hPath = CGMutablePath()
        hPath.move(to: CGPoint(x: centerX - crossSize, y: centerY))
        hPath.addLine(to: CGPoint(x: centerX + crossSize, y: centerY))
        hLine.path = hPath
        hLine.strokeColor = SKColor.green.withAlphaComponent(0.6)
        hLine.lineWidth = 2
        backgroundNode.addChild(hLine)
        
        // Vertical line
        let vLine = SKShapeNode()
        let vPath = CGMutablePath()
        vPath.move(to: CGPoint(x: centerX, y: centerY - crossSize))
        vPath.addLine(to: CGPoint(x: centerX, y: centerY + crossSize))
        vLine.path = vPath
        vLine.strokeColor = SKColor.green.withAlphaComponent(0.6)
        vLine.lineWidth = 2
        backgroundNode.addChild(vLine)
        
        // Center label
        let label = SKLabelNode(text: "Trading Scene")
        label.fontName = "Avenir-Bold"
        label.fontSize = 24
        label.fontColor = SKColor.white
        label.position = CGPoint(x: centerX, y: centerY + 80)
        label.horizontalAlignmentMode = .center
        backgroundNode.addChild(label)
        
        let subtitle = SKLabelNode(text: "1920x1080 • 60 FPS")
        subtitle.fontName = "Avenir"
        subtitle.fontSize = 16
        subtitle.fontColor = SKColor.gray
        subtitle.position = CGPoint(x: centerX, y: centerY + 50)
        subtitle.horizontalAlignmentMode = .center
        backgroundNode.addChild(subtitle)
    }
    
    /// Creates framerate indicator for performance monitoring
    private func setupFramerateIndicator() {
        let fpsLabel = SKLabelNode(text: "FPS: --")
        fpsLabel.name = "fpsLabel"
        fpsLabel.fontName = "Avenir-Mono"
        fpsLabel.fontSize = 14
        fpsLabel.fontColor = SKColor.yellow
        fpsLabel.position = CGPoint(x: 50, y: size.height - 30)
        fpsLabel.horizontalAlignmentMode = .left
        hudNode.addChild(fpsLabel)
        
        // Start framerate monitoring
        startFramerateMonitoring()
    }
    
    /// Monitors and updates framerate display
    private func startFramerateMonitoring() {
        var frameCount = 0
        var lastTime = CFAbsoluteTimeGetCurrent()
        
        let updateFPS = SKAction.run { [weak self] in
            frameCount += 1
            let currentTime = CFAbsoluteTimeGetCurrent()
            
            if currentTime - lastTime >= 1.0 {
                if let fpsLabel = self?.childNode(withName: "//fpsLabel") as? SKLabelNode {
                    fpsLabel.text = "FPS: \(frameCount)"
                }
                frameCount = 0
                lastTime = currentTime
            }
        }
        
        let waitAction = SKAction.wait(forDuration: 1.0/60.0) // Update at 60Hz
        let sequence = SKAction.sequence([updateFPS, waitAction])
        let repeatAction = SKAction.repeatForever(sequence)
        
        run(repeatAction, withKey: "fpsMonitoring")
    }
    
    // MARK: - Scene Lifecycle
    
    override func willMove(from view: SKView) {
        super.willMove(from: view)
        // Clean up any running actions
        removeAction(forKey: "fpsMonitoring")
    }
    
    // MARK: - Public Interface for Future Tasks
    
    /// Updates the scene with new market data
    func updateMarketData(tick: Int, price: Double, cash: Double) {
        // This method will be called by SceneCenterView when new data arrives
        // For now, it's a placeholder - the real implementation will be in
        // updateTickerData method that receives the full tick window
    }
    
    /// Updates the ticker with new data window
    func updateTickerData(tickWindow: [MarketTickData], priceRange: (min: Double, max: Double)?) {
        guard !tickWindow.isEmpty else { return }
        
        // Update price range if changed
        if let newRange = priceRange, let lastRange = lastPriceRange, lastRange != newRange {
            animateScaleChange(to: newRange)
        } else if let newRange = priceRange, lastPriceRange == nil {
            // First time setting price range
            animateScaleChange(to: newRange)
        }
        
        // Update the price line
        updatePriceLine(with: tickWindow, priceRange: priceRange)
        
        // Update price marker
        if let lastTick = tickWindow.last {
            updatePriceMarker(at: lastTick.price, delta: lastTick.delta, priceRange: priceRange)
        }
        
        // Update grid lines
        updateGridLines(priceRange: priceRange)
    }
    
    /// Updates the price line with new tick data
    private func updatePriceLine(with tickWindow: [MarketTickData], priceRange: (min: Double, max: Double)?) {
        guard let priceRange = priceRange, !tickWindow.isEmpty else { return }
        
        let path = CGMutablePath()
        let graphWidth = size.width * 0.9 // Use 90% of screen width
        let graphHeight = size.height * 0.6 // Use 60% of screen height
        let startX = size.width * 0.05 // 5% margin from left
        
        for (index, tickData) in tickWindow.enumerated() {
            let x = startX + (CGFloat(index) / CGFloat(tickWindow.count - 1)) * graphWidth
            let y = mapPriceToY(tickData.price, range: priceRange, graphHeight: graphHeight)
            
            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        
        priceLine.path = path
    }
    
    /// Updates the price marker position and color
    private func updatePriceMarker(at price: Double, delta: Double, priceRange: (min: Double, max: Double)?) {
        guard let priceRange = priceRange else { return }
        
        let graphWidth = size.width * 0.9
        let graphHeight = size.height * 0.6
        let startX = size.width * 0.05
        let endX = startX + graphWidth
        
        // Position marker at the rightmost position
        let x = endX
        let y = mapPriceToY(price, range: priceRange, graphHeight: graphHeight)
        
        priceMarker.position = CGPoint(x: x, y: y)
        
        // Update color based on delta
        if delta > 0 {
            priceMarker.fillColor = SKColor.green
            priceMarker.strokeColor = SKColor.white
        } else if delta < 0 {
            priceMarker.fillColor = SKColor.red
            priceMarker.strokeColor = SKColor.white
        } else {
            priceMarker.fillColor = SKColor.yellow
            priceMarker.strokeColor = SKColor.white
        }
        
        // Add spark effect for large deltas
        if abs(delta) > 0.5 {
            addSparkEffect(at: priceMarker.position)
        }
    }
    
    /// Maps price to Y coordinate in the graph
    private func mapPriceToY(_ price: Double, range: (min: Double, max: Double), graphHeight: CGFloat) -> CGFloat {
        let normalizedPrice = (price - range.min) / (range.max - range.min)
        let centerY = size.height * 0.5
        let offsetY = (normalizedPrice - 0.5) * graphHeight
        return centerY + offsetY
    }
    
    /// Adds spark effect for significant price changes
    private func addSparkEffect(at position: CGPoint) {
        let spark = SKShapeNode(circleOfRadius: 12)
        spark.position = position
        spark.fillColor = SKColor.yellow
        spark.strokeColor = SKColor.orange
        spark.lineWidth = 2
        spark.alpha = 0.8
        spark.zPosition = 15
        
        addChild(spark)
        
        // Animate spark
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let scaleUp = SKAction.scale(to: 2.0, duration: 0.3)
        let group = SKAction.group([fadeOut, scaleUp])
        let remove = SKAction.removeFromParent()
        let sequence = SKAction.sequence([group, remove])
        
        spark.run(sequence)
    }
    
    /// Animates scale change when price range changes
    private func animateScaleChange(to newRange: (min: Double, max: Double)) {
        guard !isAnimatingScale else { return }
        
        isAnimatingScale = true
        lastPriceRange = newRange
        
        let duration: TimeInterval = 0.25
        let fadeOut = SKAction.fadeOut(withDuration: duration * 0.5)
        let fadeIn = SKAction.fadeIn(withDuration: duration * 0.5)
        let sequence = SKAction.sequence([fadeOut, fadeIn])
        
        graphNode.run(sequence) {
            self.isAnimatingScale = false
        }
    }
    
    /// Updates grid lines based on current price range
    private func updateGridLines(priceRange: (min: Double, max: Double)?) {
        guard let priceRange = priceRange else { return }
        
        let graphWidth = size.width * 0.9
        let graphHeight = size.height * 0.6
        let startX = size.width * 0.05
        let startY = size.height * 0.2
        
        // Update horizontal grid lines (price levels)
        for i in 0..<5 {
            guard i < gridLines.count else { continue }
            let line = gridLines[i]
            let y = startY + (CGFloat(i) / 4.0) * graphHeight
            
            let path = CGMutablePath()
            path.move(to: CGPoint(x: startX, y: y))
            path.addLine(to: CGPoint(x: startX + graphWidth, y: y))
            line.path = path
        }
        
        // Update vertical grid lines (time markers)
        for i in 0..<10 {
            let lineIndex = 5 + i
            guard lineIndex < gridLines.count else { continue }
            let line = gridLines[lineIndex]
            let x = startX + (CGFloat(i) / 9.0) * graphWidth
            
            let path = CGMutablePath()
            path.move(to: CGPoint(x: x, y: startY))
            path.addLine(to: CGPoint(x: x, y: startY + graphHeight))
            line.path = path
        }
    }
    
    /// Triggers trading animations (placeholder for future implementation)
    func performTradeAnimation(action: String, amount: Double) {
        // TODO: Implement trading animations in future tasks
        // This will show visual feedback for buy/sell actions
    }
}

// MARK: - Scene Factory

extension TradingScene {
    /// Creates a new TradingScene with proper configuration
    static func createScene() -> TradingScene {
        let scene = TradingScene()
        scene.size = CGSize(width: logicalWidth, height: logicalHeight)
        return scene
    }
}
