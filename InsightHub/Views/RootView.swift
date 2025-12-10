//
//  RootView.swift
//  InsightHub
//
//  Created by Jani on 12/9/25.
//

import SwiftUI

// MARK: - RootView
/// Az alkalmazás gyökér nézete
/// Felelős a platform-specifikus navigációs struktúra felépítéséért
/// iPhone: NavigationStack alapú navigáció
/// iPad: NavigationSplitView többoszlopos layout-tal (későbbi kiterjesztéshez)
struct RootView: View {
    
    // MARK: - Environment
    /// @Environment lehetővé teszi a rendszer által biztosított értékek elérését
    /// horizontalSizeClass: .compact (iPhone) vagy .regular (iPad landscape, stb.)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // MARK: - Body
    var body: some View {
        // NavigationStack: Modern navigációs konténer iOS 16+
        // Helyettesíti a régi NavigationView-t
        // Structured navigation state management-et biztosít
        NavigationStack {
            // DashboardView lesz a fő képernyő
            DashboardView()
        }
    }
}

// MARK: - Architecture Notes
/*
 🏗️ RootView Szerepe:
 
 1. Platform Adaptation:
    - Később itt dönthetjük el, hogy iPhone-on NavigationStack,
      iPaden pedig NavigationSplitView-t használunk
    - @Environment(\.horizontalSizeClass) segít a platform detektálásban
 
 2. Global State Injection:
    - Ide jönnek majd a @StateObject vagy @EnvironmentObject injekciók
    - Például: globális szolgáltatások, authentication state, stb.
 
 3. Navigation Structure:
    - NavigationStack biztosítja a push/pop alapú navigációt
    - Type-safe navigation iOS 16+-tól NavigationPath-tal
 
 🎯 Miért külön RootView?
 
 - Clean Architecture: App fájl csak az app lifecycle-ért felelős
 - Flexibility: Könnyű váltani navigációs struktúrák között
 - Testability: RootView preview-olható és tesztelhető külön
 */

// MARK: - Preview
#Preview("iPhone") {
    RootView()
}
