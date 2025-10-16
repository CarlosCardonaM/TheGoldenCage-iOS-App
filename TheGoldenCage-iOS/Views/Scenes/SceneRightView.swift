//
//  SceneRightView.swift
//  TheGoldenCage-iOS
//
//  Created by Carlos Cardona on 16/10/25.
//

import SwiftUI

/// Right scene for hack shop and upgrades
/// Shows available hacks and allows purchasing upgrades
struct SceneRightView: View {
    @EnvironmentObject private var gameController: GameController
    @State private var availableHacks: [HackItem] = []
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with current cash
            ShopHeader()
            
            // Available hacks list
            HacksListView(hacks: availableHacks)
            
            // Purchase controls
            PurchaseControls()
        }
        .navigationTitle("Shop")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadMockHacks()
        }
    }
    
    /// Loads mock hack data (will be replaced with real hacks from GameController in future iterations)
    private func loadMockHacks() {
        availableHacks = [
            HackItem(
                id: "HACK_ACQ_001",
                name: "Market Scanner",
                tree: .acquisition,
                type: .passive,
                description: "Aumenta la volatilidad base del mercado para detectar más oportunidades.",
                cost: 80,
                effects: ["ModifyVolatility: +15%"]
            ),
            HackItem(
                id: "HACK_ACQ_002",
                name: "Short Position Amplifier",
                tree: .acquisition,
                type: .exploit,
                description: "Amplifica las ganancias de las posiciones en corto.",
                cost: 150,
                effects: ["MultiplyPLOnShorts: +50%"]
            ),
            HackItem(
                id: "HACK_FIL_001",
                name: "Volatility Booster",
                tree: .filtering,
                type: .passive,
                description: "Aumenta significativamente la volatilidad base del mercado.",
                cost: 200,
                effects: ["ModifyVolatility: +30%"]
            ),
            HackItem(
                id: "HACK_FIL_002",
                name: "Negative News Filter",
                tree: .filtering,
                type: .exploit,
                description: "Filtra eventos de noticias negativas con probabilidad del 25%.",
                cost: 180,
                effects: ["IgnoreNegativeEvent: 25%"]
            ),
            HackItem(
                id: "HACK_MAN_001",
                name: "Market Manipulator",
                tree: .manipulation,
                type: .exploit,
                description: "Manipula temporalmente los parámetros del mercado.",
                cost: 300,
                effects: ["MarketManipulation: +20%"]
            )
        ]
    }
}

/// Header showing current cash and shop info
private struct ShopHeader: View {
    @EnvironmentObject private var gameController: GameController
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Hack Shop")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("Cash")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text("Available Hacks")
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("$\(String(format: "%.0f", gameController.cash))")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }
}

/// List of available hacks
private struct HacksListView: View {
    let hacks: [HackItem]
    
    var body: some View {
        List(hacks) { hack in
            HackRowView(hack: hack)
        }
        .listStyle(PlainListStyle())
    }
}

/// Individual hack item row
private struct HackRowView: View {
    let hack: HackItem
    
    var treeColor: Color {
        switch hack.tree {
        case .acquisition: return .blue
        case .filtering: return .green
        case .manipulation: return .red
        }
    }
    
    var typeIcon: String {
        switch hack.type {
        case .passive: return "infinity"
        case .exploit: return "bolt"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with name and tree
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(hack.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 8) {
                        Text(hack.tree.rawValue.capitalized)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(treeColor.opacity(0.2))
                            .foregroundColor(treeColor)
                            .cornerRadius(8)
                        
                        Image(systemName: typeIcon)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(hack.type.rawValue.capitalized)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Text("$\(hack.cost)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            // Description
            Text(hack.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)
            
            // Effects
            VStack(alignment: .leading, spacing: 4) {
                Text("Effects:")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                ForEach(hack.effects, id: \.self) { effect in
                    Text("• \(effect)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

/// Purchase controls and actions
private struct PurchaseControls: View {
    @EnvironmentObject private var gameController: GameController
    
    var body: some View {
        VStack(spacing: 12) {
            Divider()
            
            Button("Purchase Selected") {
                // TODO: Implement hack purchase functionality in future iterations
                print("Purchase button tapped - functionality coming in future tasks")
            }
            .buttonStyle(.borderedProminent)
            .disabled(true) // Disabled until hack purchase is implemented
            .opacity(0.6)
            
            Text("Hack purchase functionality coming in future tasks")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
    }
}

/// Mock hack item for placeholder data
private struct HackItem: Identifiable {
    let id: String
    let name: String
    let tree: HackTree
    let type: HackType
    let description: String
    let cost: Int
    let effects: [String]
}

/// Hack tree enum for categorization
private enum HackTree: String {
    case acquisition = "acquisition"
    case filtering = "filtering"
    case manipulation = "manipulation"
}

/// Hack type enum for behavior
private enum HackType: String {
    case passive = "passive"
    case exploit = "exploit"
}

#Preview {
    SceneRightView()
        .environmentObject(GameController())
}
