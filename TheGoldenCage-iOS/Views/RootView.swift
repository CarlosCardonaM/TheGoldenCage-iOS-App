//
//  RootView.swift
//  TheGoldenCage-iOS
//
//  Created by Carlos Cardona on 16/10/25.
//

import SwiftUI

/// Root view that acts as the main router for the three game scenes
/// Contains the FNAF-style RouterView and manages GameController lifecycle
struct RootView: View {
    @StateObject private var gameController = GameController()
    
    var body: some View {
        NavigationView {
            RouterView()
                .environmentObject(gameController)
                .onAppear {
                    // Auto-start simulation when app launches
                    if !gameController.isSimulationRunning {
                        gameController.startNewRun()
                    }
                }
        }
        .navigationViewStyle(StackNavigationViewStyle()) // Force single view on iPad
    }
}

#Preview {
    RootView()
}