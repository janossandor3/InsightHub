//
//  UserRow.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import SwiftUI

// MARK: - User Row
/// Felhasználó sor megjelenítése
/// Használat: Dashboard lista
struct UserRow: View {
    
    // MARK: - Properties
    let user: User
    
    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            // Avatar placeholder
            Circle()
                .fill(.blue.gradient)
                .frame(width: 50, height: 50)
                .overlay {
                    Text(user.initials)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.headline)
                
                Text(user.email)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if let city = user.city {
                    Label(city, systemImage: "mappin.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            
            Spacer()
            
            // Company badge
            if let company = user.company {
                Text(company)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .cornerRadius(8)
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
        UserRow(user: .preview1)
        UserRow(user: .preview2)
        UserRow(user: .preview3)
    }
    .padding()
}
