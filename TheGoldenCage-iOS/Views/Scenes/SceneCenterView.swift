//
//  SceneCenterView.swift
//  TheGoldenCage-iOS
//
//  Created by Carlos Cardona on 16/10/25.
//

import SwiftUI
import SpriteKit
import GameDomain

/// Central scene for trading and market visualization
/// Contains SpriteKit container and trading HUD
struct SceneCenterView: View {
    @EnvironmentObject private var gameController: GameController
    @State private var tradingScene: TradingScene?
    @State private var hasInitializedScene: Bool = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Main SpriteKit Scene (full screen)
                SpriteView(scene: tradingScene ?? createTradingScene())
                    .ignoresSafeArea(.all, edges: .all)
                
                // Top HUD Overlay
                VStack {
                    TradingHUD()
                        .background(Color.black.opacity(0.8))
                        .frame(height: 80)
                    
                    Spacer()
                    
                    // Bottom HUD Overlay (reserved for future trading controls)
                    BottomHUD()
                        .background(Color.black.opacity(0.8))
                        .frame(height: 60)
                }
            }
        }
        .navigationTitle("Trade")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            setupTradingScene()
            // Telemetry stub for entering trade scene
            print("Entered Trade Scene")
            // TODO: Send telemetry event when telemetry system is implemented
        }
        .onDisappear {
            // Keep scene alive - don't destroy it when navigating away
            // This ensures the TradingScene persists across pane changes
        }
        .onChange(of: gameController.currentTick) { _, _ in
            updateSceneWithGameData()
        }
        .onChange(of: gameController.currentPrice) { _, _ in
            updateSceneWithGameData()
        }
        .onChange(of: gameController.cash) { _, _ in
            updateSceneWithGameData()
        }
        .onChange(of: gameController.tickWindow) { _, _ in
            updateTickerData()
        }
    }
    
    /// Creates the trading scene if it doesn't exist
    private func createTradingScene() -> TradingScene {
        let scene = TradingScene.createScene()
        return scene
    }
    
    /// Sets up the trading scene (called once)
    private func setupTradingScene() {
        if !hasInitializedScene {
            tradingScene = createTradingScene()
            hasInitializedScene = true
            print("TradingScene initialized and will persist across pane changes")
        }
    }
    
    /// Updates the scene with current game data
    private func updateSceneWithGameData() {
        tradingScene?.updateMarketData(
            tick: gameController.currentTick,
            price: gameController.currentPrice,
            cash: gameController.cash
        )
    }
    
    /// Updates the ticker with new data window
    private func updateTickerData() {
        guard let scene = tradingScene else { return }
        
        let priceRange = gameController.getPriceRange()
        scene.updateTickerData(tickWindow: gameController.tickWindow, priceRange: priceRange)
    }
}

/// Trading HUD showing current market state
private struct TradingHUD: View {
    @EnvironmentObject private var gameController: GameController
    
    var body: some View {
        HStack {
            // Tick Info
            VStack(alignment: .leading, spacing: 4) {
                Text("Tick")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text("\(gameController.currentTick)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            // Price Info
            VStack(alignment: .center, spacing: 4) {
                Text("INDEX")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(String(format: "$%.2f", gameController.currentPrice))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
            
            Spacer()
            
            // P/L Info
            VStack(alignment: .center, spacing: 4) {
                Text("P/L")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(String(format: "$%.2f", gameController.currentPL))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(gameController.currentPL >= 0 ? .green : .red)
            }
            
            Spacer()
            
            // Cash Info
            VStack(alignment: .trailing, spacing: 4) {
                Text("Cash")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(String(format: "$%.0f", gameController.cash))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }
}


/// Bottom HUD for trading controls
private struct BottomHUD: View {
    @EnvironmentObject private var gameController: GameController
    @State private var isCooldownActive: Bool = false
    
    var body: some View {
        HStack(spacing: 20) {
            // Long Button
            TradingButton(
                title: "LONG",
                color: .green,
                isEnabled: !gameController.hasOpenPosition && !isCooldownActive
            ) {
                executeTradeAction(.goLong(symbol: "INDEX", size: 100))
            }
            
            // Short Button
            TradingButton(
                title: "SHORT",
                color: .red,
                isEnabled: !gameController.hasOpenPosition && !isCooldownActive
            ) {
                executeTradeAction(.goShort(symbol: "INDEX", size: 100))
            }
            
            // Close Button
            TradingButton(
                title: "CLOSE",
                color: .orange,
                isEnabled: gameController.hasOpenPosition && !isCooldownActive
            ) {
                executeTradeAction(.close(symbol: "INDEX"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }
    
    private func executeTradeAction(_ action: TradeAction) {
        guard !isCooldownActive else { return }
        
        // Execute trade action
        gameController.performAction(action)
        
        // Start cooldown
        isCooldownActive = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isCooldownActive = false
        }
        
        // Telemetry stub
        print("TradeExecuted: \(action)")
        // TODO: Send telemetry event when telemetry system is implemented
    }
}

/// Trading button component
private struct TradingButton: View {
    let title: String
    let color: Color
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(isEnabled ? .white : .gray)
                .frame(width: 80, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isEnabled ? color : Color.gray.opacity(0.3))
                )
        }
        .disabled(!isEnabled)
        .scaleEffect(isEnabled ? 1.0 : 0.95)
        .animation(.easeInOut(duration: 0.1), value: isEnabled)
    }
}

#Preview {
    NavigationView {
        SceneCenterView()
            .environmentObject(GameController())
    }
}
