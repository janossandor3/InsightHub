//
//  ProductRow.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import SwiftUI

// MARK: - Product Row
/// Termék sor megjelenítése
/// Használat: Dashboard lista
struct ProductRow: View {
    
    // MARK: - Properties
    let product: Product
    
    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            // Product image placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(.orange.gradient)
                .frame(width: 60, height: 60)
                .overlay {
                    Image(systemName: "cube.box.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
            
            // Product info
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(product.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 8) {
                    // Price
                    Text(product.formattedPrice)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.green)
                    
                    // Rating
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                        Text(String(format: "%.1f", product.rating))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Stock status
            VStack(alignment: .trailing, spacing: 4) {
                Circle()
                    .fill(product.inStock ? .green : .red)
                    .frame(width: 8, height: 8)
                
                Text(product.stockStatus)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Preview
#Preview {
    VStack {
        ProductRow(product: .preview1)
        ProductRow(product: .preview2)
        ProductRow(product: .preview3)
    }
    .padding()
}
