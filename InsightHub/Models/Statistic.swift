//
//  Statistic.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Statistic Model
/// Statisztikai adat modell
/// Dashboard metrikákhoz használt általános statisztika struktúra
/// Flexibilis design: bármilyen számszerű metrika reprezentálására alkalmas
struct Statistic: Codable, Identifiable, Sendable {
    
    // MARK: - Properties
    
    /// Egyedi azonosító
    let id: String
    
    /// Statisztika címe (pl. "Összes Felhasználó")
    let title: String
    
    /// Aktuális érték
    let value: Double
    
    /// Mértékegység (pl. "db", "%", "Ft", "$")
    let unit: String
    
    /// Változás az előző időszakhoz képest (opcionális)
    /// Pozitív = növekedés, Negatív = csökkenés
    let change: Double?
    
    /// Időszak leírása (pl. "vs előző hónap", "YoY")
    let period: String?
    
    /// Kategória (pl. "Users", "Sales", "Performance")
    let category: StatisticCategory
    
    /// Időbélyeg - mikor lett generálva az adat
    let timestamp: Date
    
    // MARK: - Computed Properties
    
    /// Formázott érték megjelenítéshez
    /// Példa: "1,234 db" vagy "45.6%"
    var formattedValue: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 1
        
        let numberString = formatter.string(from: NSNumber(value: value)) ?? "\(value)"
        return "\(numberString) \(unit)"
    }
    
    /// Változás formázva
    /// Példa: "+12.5%" vagy "-3.2%"
    var formattedChange: String? {
        guard let change = change else { return nil }
        let sign = change >= 0 ? "+" : ""
        return String(format: "\(sign)%.1f%%", change)
    }
    
    /// Van-e pozitív változás
    /// UI-ban különböző színnel jeleníthető meg (zöld/piros)
    var isPositiveChange: Bool {
        change ?? 0 >= 0
    }
    
    /// Change emoji reprezentáció
    /// 📈 = növekedés, 📉 = csökkenés, ➡️ = nincs változás
    var trendEmoji: String {
        guard let change = change else { return "➡️" }
        if change > 0 { return "📈" }
        if change < 0 { return "📉" }
        return "➡️"
    }
}

// MARK: - Statistic Category
/// Statisztika kategóriák
/// Segít csoportosítani és vizuálisan megkülönböztetni a különböző típusú metrikákat
enum StatisticCategory: String, Codable, Sendable {
    case users = "Users"
    case products = "Products"
    case sales = "Sales"
    case performance = "Performance"
    case engagement = "Engagement"
    case revenue = "Revenue"
    
    /// SF Symbol ikon név a kategóriához
    /// Használat: SwiftUI Image(systemName:)
    var iconName: String {
        switch self {
        case .users:
            return "person.3.fill"
        case .products:
            return "cube.box.fill"
        case .sales:
            return "cart.fill"
        case .performance:
            return "chart.line.uptrend.xyaxis"
        case .engagement:
            return "hand.thumbsup.fill"
        case .revenue:
            return "dollarsign.circle.fill"
        }
    }
    
    /// Kategória színe (String, mert Sendable kell)
    /// SwiftUI-ban: Color(hex: category.colorHex)
    var colorHex: String {
        switch self {
        case .users:
            return "#007AFF"      // Kék
        case .products:
            return "#FF9500"     // Narancs
        case .sales:
            return "#34C759"     // Zöld
        case .performance:
            return "#AF52DE"     // Lila
        case .engagement:
            return "#FF2D55"     // Piros
        case .revenue:
            return "#5AC8FA"     // Világoskék
        }
    }
}

// MARK: - Architecture Notes
/*
 📊 Statistic Model Tervezési Filozófia:
 
 1. Flexibilis Design:
    - Bármilyen numerikus metrika reprezentálható
    - Nem kötött specifikus üzleti logikához
    - Újrafelhasználható különböző kontextusokban
 
 2. String ID:
    - Int helyett String (pl. "total-users", "monthly-sales")
    - Beszédes azonosítók
    - Könnyebb debugging
 
 3. Optional change és period:
    - Nem minden statisztikának van trendje
    - Rugalmasság: ha nincs change, nem jelenik meg
 
 4. Date timestamp:
    - Tudod mikor volt aktuális az adat
    - Fontos adatfrissítési logikához
    - Cache invalidation-höz használható
 
 5. Computed Properties:
    - UI-friendly formatálás
    - Konzisztens megjelenítés
    - Centralizált formatálási logika
 
 🎯 Miért enum a Category?
 
 - Type safety: nem lehet typo
 - Exhaustive switch: compiler warning ha elfelejtesz egy case-t
 - Raw value: Codable support
 - Associated properties: ikon és szín minden kategóriához
 
 🔗 Használat:
 
 Dashboard cards → Statistic model-ek → Különböző kategóriák → Vizuális megkülönböztetés
 */

// MARK: - Mock Data
extension Statistic {
    /// Mock statisztika generálása
    static func mock(
        id: String = UUID().uuidString,
        category: StatisticCategory = .users
    ) -> Statistic {
        let titles: [StatisticCategory: [String]] = [
            .users: ["Aktív Felhasználók", "Új Regisztrációk", "Online Felhasználók"],
            .products: ["Termékek Száma", "Új Termékek", "Elérhető Termékek"],
            .sales: ["Napi Eladások", "Havi Eladások", "Összes Eladás"],
            .performance: ["Átlagos Válaszidő", "Uptime", "API Hívások"],
            .engagement: ["Napi Látogatók", "Átlagos Session", "Visszatérő Userek"],
            .revenue: ["Napi Bevétel", "Havi Bevétel", "Éves Bevétel"]
        ]
        
        let units: [StatisticCategory: String] = [
            .users: "fő",
            .products: "db",
            .sales: "db",
            .performance: "ms",
            .engagement: "%",
            .revenue: "Ft"
        ]
        
        let title = titles[category]?.randomElement() ?? "Metrika"
        let unit = units[category] ?? "db"
        let value = Double.random(in: 100...10000)
        let change = Double.random(in: -20...30)
        
        return Statistic(
            id: id,
            title: title,
            value: value,
            unit: unit,
            change: change,
            period: "vs előző hónap",
            category: category,
            timestamp: Date()
        )
    }
    
    /// Mock statisztika lista minden kategóriából
    static func mockList(count: Int = 6) -> [Statistic] {
        let categories: [StatisticCategory] = [
            .users, .products, .sales, .performance, .engagement, .revenue
        ]
        
        return (0..<count).map { index in
            let category = categories[index % categories.count]
            return Statistic.mock(id: "stat-\(index)", category: category)
        }
    }
}

// MARK: - Preview Support
#if DEBUG
extension Statistic {
    static let preview1 = Statistic(
        id: "total-users",
        title: "Összes Felhasználó",
        value: 12847,
        unit: "fő",
        change: 15.3,
        period: "vs múlt hónap",
        category: .users,
        timestamp: Date()
    )
    
    static let preview2 = Statistic(
        id: "daily-sales",
        title: "Napi Eladások",
        value: 342,
        unit: "db",
        change: -5.2,
        period: "vs tegnap",
        category: .sales,
        timestamp: Date()
    )
    
    static let preview3 = Statistic(
        id: "revenue",
        title: "Havi Bevétel",
        value: 1250000,
        unit: "Ft",
        change: 23.7,
        period: "vs előző hónap",
        category: .revenue,
        timestamp: Date()
    )
}
#endif
