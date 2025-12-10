//
//  InsightHubApp.swift
//  InsightHub
//
//  Created by Jani on 12/9/25.
//

import SwiftUI

// MARK: - App Entry Point
/// Az alkalmazás belépési pontja
/// Az @main attribútum jelzi a Swift számára, hogy ez a fő alkalmazás struktúra
@main
struct InsightHubApp: App {
    
    // MARK: - Scene Definition
    /// A `body` property határozza meg az alkalmazás ablakait és scene-jeit
    /// WindowGroup: Automatikusan kezeli az ablakokat platformonként (iPhone, iPad, Mac)
    var body: some Scene {
        WindowGroup {
            // RootView lesz az alkalmazás gyökér nézete
            // Ez felelős a navigációs hierarchia felépítéséért
            RootView()
        }
    }
}

// MARK: - Architecture Notes
/*
 📐 Projekt Architektúra: MVVM + Clean Architecture
 
 A projekt struktúrája:
 
 ┌─────────────────────────────────────────────┐
 │               Views (SwiftUI)                │
 │  - RootView, DashboardView                  │
 │  - UI megjelenítés, user interakciók        │
 └──────────────────┬──────────────────────────┘
                    │
                    │ @Published / @StateObject
                    ↓
 ┌─────────────────────────────────────────────┐
 │         ViewModels (@MainActor)             │
 │  - DashboardViewModel                        │
 │  - UI logika, state management              │
 │  - Main thread-en fut minden UI update      │
 └──────────────────┬──────────────────────────┘
                    │
                    │ async/await hívások
                    ↓
 ┌─────────────────────────────────────────────┐
 │         Services / Repositories              │
 │  - Business logika                           │
 │  - Adatfeldolgozás, cache kezelés           │
 │  - Actor-alapú thread-safety                │
 └──────────────────┬──────────────────────────┘
                    │
                    │ async/await network calls
                    ↓
 ┌─────────────────────────────────────────────┐
 │            Networking Layer                  │
 │  - API client                                │
 │  - URLSession alapú hálózati hívások        │
 │  - Structured Concurrency                    │
 └──────────────────┬──────────────────────────┘
                    │
                    ↓
 ┌─────────────────────────────────────────────┐
 │              Models                          │
 │  - Data struktúrák (Codable)                │
 │  - DTOs, Entities                           │
 └─────────────────────────────────────────────┘

 🎯 Miért ez a struktúra?
 
 1. Separation of Concerns: Minden réteg egy felelősségi körrel
 2. Tesztelhetőség: Minden réteg külön unit tesztelhető
 3. Újrafelhasználhatóság: Services több ViewModelben is használhatók
 4. Skálázhatóság: Könnyű új funkciók hozzáadása
 5. Thread Safety: Actor és @MainActor használatával biztonságos konkurencia
 */
