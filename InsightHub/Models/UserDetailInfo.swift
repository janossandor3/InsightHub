//
//  UserDetailInfo.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - User Detail Info
/// Részletes user információ több API endpoint aggregálásával
/// **Használat:** User detail screen
/// **Pattern:** async let párhuzamos fetch több endpoint-ról
struct UserDetailInfo: Identifiable, Sendable {
    
    // MARK: - Properties
    
    let id: Int
    
    /// Alap user adat
    let user: User
    
    /// User által létrehozott post-ok száma
    let postCount: Int
    
    /// User által írt comment-ek száma
    let commentCount: Int
    
    /// User aktivitási score (derived)
    let activityScore: Double
    
    init(user: User, postCount: Int, commentCount: Int, activityScore: Double) {
        self.id = user.id
        self.user = user
        self.postCount = postCount
        self.commentCount = commentCount
        self.activityScore = activityScore
    }
    
    // MARK: - Computed Properties
    
    /// Aktivitás szint string
    var activityLevel: String {
        switch activityScore {
        case 0..<30:
            return "Alacsony"
        case 30..<70:
            return "Közepes"
        default:
            return "Magas"
        }
    }
    
    /// Aktivitás emoji
    var activityEmoji: String {
        switch activityScore {
        case 0..<30:
            return "😴"
        case 30..<70:
            return "🙂"
        default:
            return "🔥"
        }
    }
}

// MARK: - Architecture Notes
/*
 🎯 UserDetailInfo Design:
 
 1️⃣  Aggregált modell:
    - Több API endpoint eredménye
    - user + posts + comments
    - Egy struktúrában minden info
 
 2️⃣  async let pattern-hez:
    - Párhuzamos fetch 3 endpoint-ról
    - UserListViewModel példa
    - Performance optimalizáció
 
 3️⃣  Sendable compliance:
    - Biztonságosan átadható Task-ok között
    - Actor-compatible
 
 🔗 API Endpoints:
    - GET /users/{id} → User
    - GET /users/{id}/posts → postCount
    - GET /users/{id}/comments → commentCount
 */

// MARK: - Mock Data
extension UserDetailInfo {
    static func mock(id: Int = 1, user: User) -> UserDetailInfo {
        UserDetailInfo(
            user: user,
            postCount: Int.random(in: 5...50),
            commentCount: Int.random(in: 10...100),
            activityScore: Double.random(in: 0...100)
        )
    }
    
    static let preview = UserDetailInfo(
        user: .preview1,
        postCount: 25,
        commentCount: 150,
        activityScore: 85.5
    )
}
