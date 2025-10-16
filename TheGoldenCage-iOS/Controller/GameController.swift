//
//  GameController.swift
//  TheGoldenCage-iOS
//
//  Created by Carlos Cardona on 16/10/25.
//

import SwiftUI
import GameDomain

/// Market tick data for visualization
struct MarketTickData: Equatable {
    let tick: Int
    let price: Double
    let delta: Double // Price change from previous tick
    let timestamp: Date
    
    init(tick: Int, price: Double, previousPrice: Double? = nil) {
        self.tick = tick
        self.price = price
        self.delta = previousPrice != nil ? price - previousPrice! : 0.0
        self.timestamp = Date()
    }
}

/// ObservableObject that serves as the single entry point to Domain layer
/// Orchestrates simulation without implementing domain logic itself
@MainActor
class GameController: ObservableObject {
    
    // MARK: - Published Properties (UI State)
    @Published var currentPrice: Double = 100.0
    @Published var cash: Double = 10000.0
    @Published var currentTick: Int = 0
    @Published var isSimulationRunning: Bool = false
    @Published var currentPL: Double = 0.0
    @Published var hasOpenPosition: Bool = false
    
    // MARK: - Ticker Data
    @Published var tickWindow: [MarketTickData] = []
    private let maxTickWindowSize: Int = 240 // 4 minutes at 1 tick/second
    
    // MARK: - Domain Dependencies
    private var contentRepository: ContentRepository?
    private var curveService: CurveProviding?
    private var simulationOrchestrator: SimulationOrchestrator?
    private var simulationConfig: SimulationConfig?
    
    // MARK: - Simulation State
    private var currentSimulationResult: SimulationResult?
    private var currentTickIndex: Int = 0
    private var tickTimer: Timer?
    
    // MARK: - Initialization
    init() {
        // Initialize with default values
        // Domain components will be created in startNewRun()
    }
    
    // MARK: - Public Methods
    
    /// Starts a new simulation run with the given seed
    func startNewRun(seed: UInt64 = 12345) {
        do {
            // Create simulation configuration with default values
            simulationConfig = try SimulationConfig(
                seed: seed,
                day: 1,
                week: 1,
                initialCash: 10000.0,
                initialPrice: 100.0,
                tickCount: 1,
                maxStepPct: 0.05
            )
        } catch {
            print("Failed to create simulation config: \(error)")
            return
        }
        
        // Initialize domain components
        // Create a content loader that loads from the app bundle
        // This matches the GameDomain Bible examples for iOS apps
        contentRepository = ContentRepository { filename in
            guard let url = Bundle.main.url(forResource: filename, withExtension: "json"),
                  let data = try? Data(contentsOf: url) else {
                throw ContentError.fileNotFound(filename)
            }
            return data
        }
        curveService = CurveService()
        
        // Create simulation orchestrator with dependencies
        if let contentRepo = contentRepository,
           let curve = curveService {
            simulationOrchestrator = SimulationOrchestrator(
                repository: contentRepo,
                curve: curve
            )
        }
        
        // Initialize UI state
        currentPrice = simulationConfig?.initialPrice ?? 100.0
        cash = simulationConfig?.initialCash ?? 10000.0
        currentTick = 0
        isSimulationRunning = true
        
        // Start automatic tick advancement
        startTickTimer()
        
        print("Started new simulation run with seed: \(seed)")
    }
    
    /// Advances the simulation by one tick
    func advanceTick() {
        guard let orchestrator = simulationOrchestrator,
              let config = simulationConfig,
              isSimulationRunning else {
            print("Cannot advance tick: simulation not running or orchestrator not initialized")
            return
        }
        
        // If we don't have a current simulation result, run a new day simulation
        if currentSimulationResult == nil {
            do {
                // Run a complete day simulation with 10 ticks
                // Create a new config with 10 ticks since tickCount is immutable
                let dayConfig = try SimulationConfig(
                    seed: config.seed,
                    day: config.day,
                    week: config.week,
                    initialCash: config.initialCash,
                    initialPrice: config.initialPrice,
                    tickCount: 10,
                    maxStepPct: config.maxStepPct
                )
                
                // Run day simulation with no active hacks and no trading strategy
                // This matches the GameDomain Bible example for basic simulation
                currentSimulationResult = try orchestrator.runDay(
                    config: dayConfig,
                    activeHackIDs: [],
                    strategy: nil
                )
                currentTickIndex = 0
            } catch {
                print("Failed to run simulation: \(error)")
                return
            }
        }
        
            // Advance to next tick in current simulation
            if let result = currentSimulationResult,
               currentTickIndex < result.ticks.count {
                let tick = result.ticks[currentTickIndex]
                let previousPrice = currentPrice
                
                currentTick += 1
                currentTickIndex += 1
                currentPrice = tick.price
                cash = result.finalCash // For now, use final cash (will be improved in later iterations)
                
                // Add to tick window
                let tickData = MarketTickData(tick: currentTick, price: currentPrice, previousPrice: previousPrice)
                addToTickWindow(tickData)
                
                print("Advanced to tick \(currentTick), price: \(currentPrice), cash: \(cash)")
            } else {
                // End of current simulation, start a new one
                currentSimulationResult = nil
                advanceTick() // Recursive call to start new simulation
            }
    }
    
    /// Adds a tick to the sliding window
    private func addToTickWindow(_ tickData: MarketTickData) {
        tickWindow.append(tickData)
        
        // Maintain window size
        if tickWindow.count > maxTickWindowSize {
            tickWindow.removeFirst()
        }
    }
    
    /// Performs a trade action
    func performAction(_ action: TradeAction) {
        guard simulationOrchestrator != nil,
              simulationConfig != nil,
              isSimulationRunning else {
            print("Cannot perform action: simulation not running or orchestrator not initialized")
            return
        }
        
        // Simulate trading actions (will be replaced with real domain logic)
        switch action {
        case .goLong:
            if !hasOpenPosition {
                hasOpenPosition = true
                currentPL = 0.0
                print("Opened LONG position at price: \(currentPrice)")
                // TODO: Integrate with real trading system
            }
        case .goShort:
            if !hasOpenPosition {
                hasOpenPosition = true
                currentPL = 0.0
                print("Opened SHORT position at price: \(currentPrice)")
                // TODO: Integrate with real trading system
            }
        case .close:
            if hasOpenPosition {
                let pl = currentPL
                hasOpenPosition = false
                currentPL = 0.0
                cash += pl // Update cash with P&L
                print("Closed position with P&L: \(pl)")
                // TODO: Integrate with real trading system
            }
        case .hold:
            // Hold action - do nothing, just acknowledge
            print("Hold action - no position change")
        }
    }
    
    /// Gets the price range for the current tick window
    func getPriceRange() -> (min: Double, max: Double)? {
        guard !tickWindow.isEmpty else { return nil }
        
        let prices = tickWindow.map { $0.price }
        let minPrice = prices.min() ?? currentPrice
        let maxPrice = prices.max() ?? currentPrice
        
        // Add 5% padding
        let padding = (maxPrice - minPrice) * 0.05
        return (min: minPrice - padding, max: maxPrice + padding)
    }
    
    /// Starts the automatic tick timer
    private func startTickTimer() {
        stopTickTimer() // Stop any existing timer
        
        tickTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.advanceTick()
            }
        }
        print("Started automatic tick timer (1 tick/second)")
    }
    
    /// Stops the automatic tick timer
    private func stopTickTimer() {
        tickTimer?.invalidate()
        tickTimer = nil
        print("Stopped automatic tick timer")
    }
    
    /// Stops the current simulation
    func stopSimulation() {
        isSimulationRunning = false
        stopTickTimer()
        print("Simulation stopped")
    }
    
    /// Resets the simulation to initial state
    func resetSimulation() {
        currentSimulationResult = nil
        currentTickIndex = 0
        currentTick = 0
        tickWindow.removeAll()
        
        if let config = simulationConfig {
            startNewRun(seed: config.seed)
        }
    }
}

// MARK: - Using Real GameDomain Types

// The GameDomain types are now imported and available:
// - SimulationConfig
// - SimulationOrchestrator  
// - ContentRepository
// - CurveService
// - TradeAction (from TradeSystem)

// Note: The actual GameDomain implementation provides these types with full functionality
