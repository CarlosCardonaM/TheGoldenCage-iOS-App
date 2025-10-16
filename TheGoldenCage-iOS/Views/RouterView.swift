//
//  RouterView.swift
//  TheGoldenCage-iOS
//
//  Created by Carlos Cardona on 16/10/25.
//

import SwiftUI

/// FNAF-style router with horizontal pan gestures and edge taps
/// Manages navigation between Left ⇄ Center ⇄ Right panes
struct RouterView: View {
    @EnvironmentObject private var gameController: GameController
    
    // MARK: - State
    @State private var currentPane: Pane = .center
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false
    
    // MARK: - Constants
    private let screenWidth: CGFloat = UIScreen.main.bounds.width
    private let panThreshold: CGFloat = 80 // Minimum drag distance to trigger pane change
    private let velocityThreshold: CGFloat = 800 // Minimum velocity (pts/s) to trigger pane change
    private let edgeTapZoneWidth: CGFloat = 20 // Width of edge tap zones
    private let rubberBandFactor: CGFloat = 0.5 // Rubber banding attenuation factor
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Main horizontal canvas with all three scenes
                HStack(spacing: 0) {
                    // Left Pane - News
                    SceneLeftView()
                        .frame(width: geometry.size.width)
                    
                    // Center Pane - Trading (Main scene)
                    SceneCenterView()
                        .frame(width: geometry.size.width)
                    
                    // Right Pane - Shop
                    SceneRightView()
                        .frame(width: geometry.size.width)
                }
                .offset(x: calculateOffset(for: geometry.size.width))
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentPane)
                .animation(.interactiveSpring(), value: isDragging ? dragOffset : 0)
                
                // Edge tap zones (invisible)
                EdgeTapZones(
                    currentPane: $currentPane,
                    edgeZoneWidth: edgeTapZoneWidth,
                    screenWidth: geometry.size.width,
                    screenHeight: geometry.size.height
                )
                
                // Visual indicators (optional - can be removed for cleaner look)
                PaneIndicators(currentPane: currentPane)
            }
            .clipped()
            .gesture(
                DragGesture()
                    .onChanged(handleDragChanged)
                    .onEnded(handleDragEnded)
            )
            .onChange(of: currentPane) { oldValue, newPane in
                announcePaneChange(newPane)
                // Telemetry stub
                print("PaneChanged: \(newPane)")
                // TODO: Send telemetry event when telemetry system is implemented
            }
        }
        .environmentObject(gameController)
    }
    
    // MARK: - Gesture Handling
    
    private func handleDragChanged(_ value: DragGesture.Value) {
        isDragging = true
        let translation = value.translation.width
        
        // Apply rubber banding
        if shouldApplyRubberBanding(for: translation) {
            dragOffset = translation * rubberBandFactor
        } else {
            dragOffset = translation
        }
    }
    
    private func handleDragEnded(_ value: DragGesture.Value) {
        isDragging = false
        let translation = value.translation.width
        let velocity = value.velocity.width
        
        // Check if we should change panes
        if shouldChangePane(translation: translation, velocity: velocity) {
            changePane(direction: translation > 0 ? .previous : .next)
        }
        
        // Reset drag offset with animation
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            dragOffset = 0
        }
    }
    
    // MARK: - Pane Navigation Logic
    
    private func shouldChangePane(translation: CGFloat, velocity: CGFloat) -> Bool {
        let meetsDistanceThreshold = abs(translation) > panThreshold
        let meetsVelocityThreshold = abs(velocity) > velocityThreshold
        
        return meetsDistanceThreshold || meetsVelocityThreshold
    }
    
    private func shouldApplyRubberBanding(for translation: CGFloat) -> Bool {
        let maxTranslation = screenWidth * 0.3 // 30% of screen width
        return abs(translation) > maxTranslation
    }
    
    private func changePane(direction: PaneDirection) {
        let hapticImpact = UIImpactFeedbackGenerator(style: .light)
        hapticImpact.impactOccurred()
        
        switch (currentPane, direction) {
        case (.left, .next):
            currentPane = .center
        case (.center, .next):
            currentPane = .right
        case (.center, .previous):
            currentPane = .left
        case (.right, .previous):
            currentPane = .center
        default:
            break // No change for invalid transitions
        }
    }
    
    // MARK: - Visual Calculations
    
    private func calculateOffset(for screenWidth: CGFloat) -> CGFloat {
        let baseOffset = CGFloat(currentPane.rawValue) * -screenWidth
        return baseOffset + dragOffset
    }
    
    // MARK: - Accessibility
    
    private func announcePaneChange(_ pane: Pane) {
        let announcement = "Navegando a \(pane.accessibilityName)"
        UIAccessibility.post(notification: .announcement, argument: announcement)
    }
}

// MARK: - Supporting Views

/// Edge tap zones for left/right navigation
private struct EdgeTapZones: View {
    @Binding var currentPane: Pane
    let edgeZoneWidth: CGFloat
    let screenWidth: CGFloat
    let screenHeight: CGFloat
    
    var body: some View {
        HStack(spacing: 0) {
            // Left edge tap zone
            Button(action: {
                if currentPane != .left {
                    changeToPreviousPane()
                }
            }) {
                Color.clear
                    .frame(width: edgeZoneWidth)
            }
            .accessibilityLabel("Ir a Noticias")
            .accessibilityHint("Desliza hacia la izquierda para ver las noticias")
            
            Spacer()
            
            // Right edge tap zone
            Button(action: {
                if currentPane != .right {
                    changeToNextPane()
                }
            }) {
                Color.clear
                    .frame(width: edgeZoneWidth)
            }
            .accessibilityLabel("Ir a Tienda")
            .accessibilityHint("Desliza hacia la derecha para ver la tienda")
        }
        .frame(height: screenHeight)
    }
    
    private func changeToPreviousPane() {
        let hapticImpact = UIImpactFeedbackGenerator(style: .light)
        hapticImpact.impactOccurred()
        
        switch currentPane {
        case .center:
            currentPane = .left
        case .right:
            currentPane = .center
        case .left:
            break // Already at leftmost pane
        }
    }
    
    private func changeToNextPane() {
        let hapticImpact = UIImpactFeedbackGenerator(style: .light)
        hapticImpact.impactOccurred()
        
        switch currentPane {
        case .left:
            currentPane = .center
        case .center:
            currentPane = .right
        case .right:
            break // Already at rightmost pane
        }
    }
}

/// Visual pane indicators (optional)
private struct PaneIndicators: View {
    let currentPane: Pane
    
    var body: some View {
        VStack {
            Spacer()
            
            HStack(spacing: 8) {
                ForEach(Pane.allCases, id: \.self) { pane in
                    Circle()
                        .fill(pane == currentPane ? Color.blue : Color.gray.opacity(0.5))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.bottom, 100) // Above tab bar area
        }
    }
}

// MARK: - Supporting Types

/// Available panes in the router
enum Pane: Int, CaseIterable {
    case left = 0
    case center = 1
    case right = 2
    
    var accessibilityName: String {
        switch self {
        case .left:
            return "Noticias"
        case .center:
            return "Comercio"
        case .right:
            return "Tienda"
        }
    }
}

/// Direction for pane navigation
enum PaneDirection {
    case previous
    case next
}

#Preview {
    RouterView()
        .environmentObject(GameController())
}
