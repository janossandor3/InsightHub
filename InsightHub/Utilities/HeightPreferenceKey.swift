//
//  HeightPreferenceKey.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import SwiftUI

// MARK: - Height Preference Key
/// SwiftUI Preference Key a view magasságának kommunikálásához
///
/// **Mi az a Preference Key?**
/// SwiftUI-ban a child view nem tud közvetlenül kommunikálni a parent-tel.
/// A Preference Key egy "bottom-up" kommunikációs mechanizmus:
/// Child view → Preference → Parent view
///
/// **Használat:**
/// Amikor több view-nak ugyanakkora magasnak kell lennie,
/// de nem tudjuk előre mekkora lesz (dinamikus tartalom).
struct HeightPreferenceKey: PreferenceKey {
    
    // MARK: - Default Value
    /// Kezdeti érték, mielőtt bármely view reportolna
    /// 0 = még nincs adat
    static var defaultValue: CGFloat = 0
    
    // MARK: - Reduce Function
    /// Amikor több child view is reportol magasságot,
    /// ez a függvény dönti el hogyan kombináljuk őket.
    ///
    /// - Parameters:
    ///   - value: Jelenlegi összesített érték (inout = módosítható)
    ///   - nextValue: Következő beérkező érték (closure)
    ///
    /// **Példa:**
    /// Card 1 reportol: 120pt
    /// Card 2 reportol: 150pt
    /// Card 3 reportol: 130pt
    ///
    /// reduce() hívások:
    /// 1. value = 0,   nextValue() = 120  →  value = max(0, 120) = 120
    /// 2. value = 120, nextValue() = 150  →  value = max(120, 150) = 150
    /// 3. value = 150, nextValue() = 130  →  value = max(150, 130) = 150
    ///
    /// Végeredmény: 150pt (a legnagyobb)
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - View Extension
extension View {
    
    /// Automatikusan szinkronizálja a view magasságát a legnagyobb sibling-hoz
    ///
    /// **Hogyan működik:**
    /// 1. GeometryReader méri a view natural magasságát
    /// 2. Preference key reportolja a parent-nek
    /// 3. onPreferenceChange frissíti a binding-ot
    /// 4. Parent újra renderel az új magassággal
    ///
    /// **Használat:**
    /// ```swift
    /// @State private var maxHeight: CGFloat = 0
    ///
    /// HStack {
    ///     Card1()
    ///         .frame(height: maxHeight > 0 ? maxHeight : nil)
    ///         .syncHeight(in: $maxHeight)
    ///
    ///     Card2()
    ///         .frame(height: maxHeight > 0 ? maxHeight : nil)
    ///         .syncHeight(in: $maxHeight)
    /// }
    /// ```
    ///
    /// - Parameter height: Binding a megosztott magasság értékhez
    /// - Returns: Modified view height syncing-gel
    func syncHeight(in height: Binding<CGFloat>) -> some View {
        self
            .background(
                // GeometryReader: Méri a view tényleges méretét
                GeometryReader { geometry in
                    // Clear color = invisible, csak mérésre
                    Color.clear
                        .preference(
                            key: HeightPreferenceKey.self,
                            value: geometry.size.height
                        )
                }
            )
            .onPreferenceChange(HeightPreferenceKey.self) { newHeight in
                // Amikor a preference változik, frissítsük a binding-ot
                // max(): csak növeljük, ne csökkentsük (legnagyobb elem kell)
                height.wrappedValue = max(height.wrappedValue, newHeight)
            }
    }
}

// MARK: - Architecture Notes
/*
 🎯 PreferenceKey Pattern Deep Dive:
 
 1️⃣  Bottom-Up Communication:
 
 Normal SwiftUI flow (Top-Down):
 Parent → @State → Child (parameter)
 
 PreferenceKey flow (Bottom-Up):
 Child → .preference() → Parent (.onPreferenceChange)
 
 
 2️⃣  Lifecycle Flow:
 
 ┌─────────────────────────────────────────┐
 │          Parent View                     │
 │  @State var maxHeight: CGFloat = 0      │
 │                                          │
 │  HStack {                                │
 │    Card1()                               │
 │      .syncHeight(in: $maxHeight)         │
 │    Card2()                               │
 │      .syncHeight(in: $maxHeight)         │
 │  }                                       │
 └─────────────────┬───────────────────────┘
                   │
         ┌─────────┴─────────┐
         ↓                   ↓
    ┌─────────┐         ┌─────────┐
    │ Card1   │         │ Card2   │
    │ 120pt   │         │ 150pt   │
    └────┬────┘         └────┬────┘
         │                   │
         │ .preference()     │ .preference()
         │                   │
         └─────────┬─────────┘
                   ↓
        HeightPreferenceKey.reduce()
              max(120, 150) = 150
                   ↓
         .onPreferenceChange(150)
                   ↓
           maxHeight = 150
                   ↓
         Parent re-renders
                   ↓
    ┌─────────┐         ┌─────────┐
    │ Card1   │         │ Card2   │
    │ 150pt   │         │ 150pt   │
    └─────────┘         └─────────┘
 
 
 3️⃣  Miért GeometryReader?
 
 GeometryReader: Egyetlen mód a view tényleges méretének lekérdezésére
 
 ```swift
 .background(
     GeometryReader { geo in
         // geo.size.height = rendered height
         Color.clear.preference(...)
     }
 )
 ```
 
 Alternatívák (nem működnek):
 - frame(height:) = előre beállítod, nem méred
 - Nincs "getHeight()" API SwiftUI-ban
 
 
 4️⃣  Miért max() a reduce-ben?
 
 Scenario:
 - Card1: 120pt
 - Card2: 150pt  ← Legnagyobb
 - Card3: 130pt
 
 Ha max() helyett last()-ot használnánk:
 - reduce(0, 120) = 120
 - reduce(120, 150) = 150  ← Helyes
 - reduce(150, 130) = 130  ← ROSSZ! Csökkent!
 
 Max biztosítja: mindig a legnagyobb elem magassága
 
 
 5️⃣  Performance Consideration:
 
 ⚠️ Potenciális probléma: Re-render loop
 
 Child méretét megváltoztatja → Preference change →
 Parent re-render → Child újra méretez → Preference change → ...
 
 ✅ Megoldás: maxHeight > 0 guard
 ```swift
 .frame(height: maxHeight > 0 ? maxHeight : nil)
 ```
 
 Ha maxHeight = 0, nincs explicit frame →
 Natural height renderelődik →
 Preference reportol →
 maxHeight > 0 → explicit frame →
 STABIL (nem változik tovább)
 
 
 6️⃣  Alternative Approaches:
 
 A) FixedSize (nem jó):
 ```swift
 .frame(height: 150)
 ```
 Probléma: Nem dinamikus, hardcoded
 
 B) AspectRatio (részben jó):
 ```swift
 .aspectRatio(1.0, contentMode: .fill)
 ```
 Probléma: Négyzet alakú, nem rugalmas
 
 C) PreferenceKey (LEGJOBB):
 ```swift
 .syncHeight(in: $maxHeight)
 ```
 Előnyök: Dinamikus, rugalmas, row-aware
 
 
 🎯 Real-world Use Cases:
 
 1. Grid cards (ez a projekt)
 2. Tab bar items
 3. Custom segmented controls
 4. Dynamic form fields
 5. Chat message bubbles
 
 
 💡 SwiftUI Layout System:
 
 SwiftUI layout 3 fázisból áll:
 
 1. Parent proposes size to child
    "You can be this big"
 
 2. Child chooses its size
    "I want to be this big" (natural size)
 
 3. Parent positions child
    "You're here now"
 
 PreferenceKey: Child visszajelzi a parent-nek
 "I chose this size, FYI"
 
 
 🔗 További információ:
 - WWDC 2019: SwiftUI Layout System
 - WWDC 2020: SwiftUI PreferenceKey
 - WWDC 2022: Layout Protocol
 */
