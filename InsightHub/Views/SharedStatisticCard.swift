//
//  StatisticCard.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import SwiftUI

// MARK: - Statistic Card
/// Statisztika kártya megjelenítése
/// Használat: Dashboard grid-ben
struct StatisticCard: View {
    
    // MARK: - Properties
    let statistic: Statistic
    
    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Icon és kategória
            HStack {
                Image(systemName: statistic.category.iconName)
                    .foregroundStyle(.blue)
                
                Spacer()
                
                // Trend emoji
                Text(statistic.trendEmoji)
            }
            
            // Érték
            Text(statistic.formattedValue)
                .font(.title2)
                .fontWeight(.bold)
            
            // Cím
            Text(statistic.title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            
            // Változás
            if let change = statistic.formattedChange {
                Text(change)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(statistic.isPositiveChange ? .green : .red)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Preview
#Preview {
    VStack {
        StatisticCard(statistic: .preview1)
        StatisticCard(statistic: .preview2)
        StatisticCard(statistic: .preview3)
    }
    .padding()
}
