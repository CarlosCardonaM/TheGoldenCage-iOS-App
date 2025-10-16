//
//  SceneLeftView.swift
//  TheGoldenCage-iOS
//
//  Created by Carlos Cardona on 16/10/25.
//

import SwiftUI

/// Left scene for news and day-end actions
/// Shows daily news events and provides day management controls
struct SceneLeftView: View {
    @EnvironmentObject private var gameController: GameController
    @State private var newsItems: [NewsItem] = []
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with day info
            DayHeader()
            
            // News list
            NewsListView(newsItems: newsItems)
            
            // Day-end controls
            DayEndControls()
        }
        .navigationTitle("News")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadMockNews()
        }
    }
    
    /// Loads mock news data (will be replaced with real news from GameController in future iterations)
    private func loadMockNews() {
        newsItems = [
            NewsItem(
                id: "NEWS_001",
                title: "Tech Sector Rally",
                category: "company",
                sentiment: .positive,
                magnitude: 0.12,
                description: "Major tech companies report strong earnings, driving sector-wide gains."
            ),
            NewsItem(
                id: "NEWS_002", 
                title: "Economic Uncertainty",
                category: "macro",
                sentiment: .negative,
                magnitude: -0.08,
                description: "Market volatility increases due to economic policy changes."
            ),
            NewsItem(
                id: "NEWS_003",
                title: "Energy Sector Update",
                category: "sector",
                sentiment: .neutral,
                magnitude: 0.02,
                description: "Energy companies maintain steady performance in current market conditions."
            )
        ]
    }
}

/// Header showing current day information
private struct DayHeader: View {
    @EnvironmentObject private var gameController: GameController
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Day \(gameController.currentTick / 10 + 1)")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("Tick \(gameController.currentTick)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text("Price: $\(String(format: "%.2f", gameController.currentPrice))")
                    .font(.subheadline)
                    .foregroundColor(.green)
                
                Spacer()
                
                Text("Cash: $\(String(format: "%.0f", gameController.cash))")
                    .font(.subheadline)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }
}

/// List of news events for the current day
private struct NewsListView: View {
    let newsItems: [NewsItem]
    
    var body: some View {
        List(newsItems) { item in
            NewsRowView(item: item)
        }
        .listStyle(PlainListStyle())
    }
}

/// Individual news item row
private struct NewsRowView: View {
    let item: NewsItem
    
    var sentimentColor: Color {
        switch item.sentiment {
        case .positive: return .green
        case .negative: return .red
        case .neutral: return .gray
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(item.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text(item.category.capitalized)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray5))
                    .cornerRadius(8)
            }
            
            Text(item.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Text("Impact: \(String(format: "%.1f%%", item.magnitude * 100))")
                    .font(.caption)
                    .foregroundColor(sentimentColor)
                
                Spacer()
                
                Image(systemName: sentimentIcon)
                    .foregroundColor(sentimentColor)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var sentimentIcon: String {
        switch item.sentiment {
        case .positive: return "arrow.up.right"
        case .negative: return "arrow.down.right"
        case .neutral: return "minus"
        }
    }
}

/// Day-end controls and actions
private struct DayEndControls: View {
    @EnvironmentObject private var gameController: GameController
    
    var body: some View {
        VStack(spacing: 12) {
            Divider()
            
            Button("End Day") {
                // TODO: Implement end day functionality in task 3.5
                // This will trigger day-end calculations and progression
                print("End Day button tapped - functionality coming in task 3.5")
            }
            .buttonStyle(.borderedProminent)
            .disabled(true) // Disabled until task 3.5
            .opacity(0.6)
            
            Text("End Day functionality coming in Task 3.5")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
    }
}

/// Mock news item for placeholder data
private struct NewsItem: Identifiable {
    let id: String
    let title: String
    let category: String
    let sentiment: Sentiment
    let magnitude: Double
    let description: String
}

/// Sentiment enum for news items
private enum Sentiment {
    case positive
    case negative
    case neutral
}

#Preview {
    SceneLeftView()
        .environmentObject(GameController())
}
