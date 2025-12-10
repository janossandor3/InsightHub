//
//  Array+Chunked.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Array Extension
extension Array {
    
    /// Array felosztása kisebb chunk-okra (darabokra)
    ///
    /// **Példa:**
    /// ```swift
    /// let numbers = [1, 2, 3, 4, 5, 6, 7]
    /// let chunked = numbers.chunked(into: 3)
    /// // Result: [[1, 2, 3], [4, 5, 6], [7]]
    /// ```
    ///
    /// **Dashboard használat:**
    /// ```swift
    /// let stats = [stat1, stat2, stat3, stat4, stat5, stat6]
    /// let rows = stats.chunked(into: 2)  // iPhone: 2 oszlop
    /// // Result: [[stat1, stat2], [stat3, stat4], [stat5, stat6]]
    ///
    /// ForEach(rows) { row in
    ///     HStack {
    ///         ForEach(row) { stat in
    ///             Card(stat)
    ///         }
    ///     }
    /// }
    /// ```
    ///
    /// - Parameter size: Chunk mérete (hány elem legyen egy chunk-ban)
    /// - Returns: 2D array (array of arrays)
    func chunked(into size: Int) -> [[Element]] {
        // stride: léptet 0-tól count-ig, size lépésekkel
        // Példa: [0, 3, 6] ha size = 3 és count = 7
        stride(from: 0, to: count, by: size).map { startIndex in
            // Slice: startIndex-től min(startIndex + size, count)-ig
            // Swift.min: ne lépjünk túl a count-on (utolsó chunk kisebb lehet)
            let endIndex = Swift.min(startIndex + size, count)
            return Array(self[startIndex..<endIndex])
        }
    }
}

// MARK: - Architecture Notes
/*
 🔧 chunked(into:) Method Breakdown:
 
 1️⃣  stride(from:to:by:) - Lazy Sequence
 
 ```swift
 stride(from: 0, to: 10, by: 3)
 // Generates: 0, 3, 6, 9
 ```
 
 **Miért stride és nem for loop?**
 - Functional programming style
 - Lazy evaluation (hatékony)
 - Chainable (map-elhető)
 
 
 2️⃣  Array Slicing
 
 ```swift
 let array = [1, 2, 3, 4, 5]
 let slice = array[0..<3]  // ArraySlice<Int>
 let newArray = Array(slice)  // [Int]
 ```
 
 **ArraySlice vs Array:**
 - ArraySlice: View az eredeti array-re (nem másolás)
 - Array(): Új array létrehozása (másolás)
 
 Mi Array()-t használunk, mert:
 - Független eredményt akarunk
 - Nincs retention cycle
 
 
 3️⃣  Swift.min vs min()
 
 ```swift
 let numbers = [1, 2, 3]
 Swift.min(5, 10)  // 5 (két szám közül)
 numbers.min()     // 1 (collection minimum)
 ```
 
 **Miért Swift.min?**
 - Namespace disambiguation
 - Array.min() vs top-level min()
 
 
 4️⃣  Edge Cases:
 
 A) Üres array:
 ```swift
 [].chunked(into: 3)
 // Result: []
 ```
 
 B) size > count:
 ```swift
 [1, 2].chunked(into: 5)
 // Result: [[1, 2]]
 ```
 
 C) Perfekt osztható:
 ```swift
 [1, 2, 3, 4].chunked(into: 2)
 // Result: [[1, 2], [3, 4]]
 ```
 
 D) Nem osztható maradék nélkül:
 ```swift
 [1, 2, 3, 4, 5].chunked(into: 2)
 // Result: [[1, 2], [3, 4], [5]]
 ```
 
 
 5️⃣  Performance:
 
 Time complexity: O(n)
 - stride: O(n/size) iterations
 - Slice + Array: O(size) copy per iteration
 - Total: O((n/size) * size) = O(n)
 
 Space complexity: O(n)
 - Új 2D array létrehozása
 
 
 6️⃣  Alternative Implementations:
 
 A) For loop (imperative):
 ```swift
 func chunked(into size: Int) -> [[Element]] {
     var result: [[Element]] = []
     var chunk: [Element] = []
     
     for element in self {
         chunk.append(element)
         if chunk.count == size {
             result.append(chunk)
             chunk = []
         }
     }
     
     if !chunk.isEmpty {
         result.append(chunk)
     }
     
     return result
 }
 ```
 Probléma: Verbose, több state
 
 B) reduce (functional):
 ```swift
 func chunked(into size: Int) -> [[Element]] {
     self.reduce(into: []) { result, element in
         if result.isEmpty || result.last!.count == size {
             result.append([element])
         } else {
             result[result.count - 1].append(element)
         }
     }
 }
 ```
 Probléma: Bonyolultabb, nehéz követni
 
 C) stride + map (mi ezt használjuk):
 ```swift
 func chunked(into size: Int) -> [[Element]] {
     stride(from: 0, to: count, by: size).map {
         Array(self[$0..<Swift.min($0 + size, count)])
     }
 }
 ```
 Előnyök: Tömör, olvasható, hatékony
 
 
 🎯 Real-world Use Cases:
 
 1. Grid layouts (ez a projekt):
    6 statisztika → [[s1,s2], [s3,s4], [s5,s6]]
 
 2. Pagination:
    100 items → 10 pages of 10
 
 3. Batch processing:
    1000 API calls → batches of 50
 
 4. Table rows:
    Data → rows of N columns
 
 5. Image grids:
    Photos → grid rows
 
 
 💡 Why Not Use LazyVGrid Directly?
 
 LazyVGrid probléma:
 ```swift
 LazyVGrid(columns: [.flexible(), .flexible()]) {
     ForEach(items) { item in
         Card(item)
     }
 }
 ```
 
 Issue: Nem tudunk row-wise height syncing-et csinálni!
 Minden card independent.
 
 Chunked + Manual rows:
 ```swift
 ForEach(items.chunked(into: 2)) { row in
     HStack {
         ForEach(row) { item in
             Card(item)
                 .syncHeight(in: $maxHeight)  ← Per-row sync!
         }
     }
 }
 ```
 
 Benefit: Minden row saját height sync-je van.
 
 
 🔗 Swift Standard Library:
 
 Hasonló method-ok:
 - split(separator:) - predicate alapján oszt
 - partition(by:) - rendez és oszt
 - chunked(into:) - Swift Algorithms package-ben van!
 
 Mi saját implementációt használunk:
 - Nincs external dependency
 - Egyszerű use case
 - Full control
 */

// MARK: - Example Usage
#if DEBUG
extension Array {
    static func _testChunked() {
        let numbers = [1, 2, 3, 4, 5, 6, 7]
        
        print("Original: \(numbers)")
        print("Chunked(3): \(numbers.chunked(into: 3))")
        // Output: [[1, 2, 3], [4, 5, 6], [7]]
        
        print("Chunked(2): \(numbers.chunked(into: 2))")
        // Output: [[1, 2], [3, 4], [5, 6], [7]]
        
        print("Chunked(10): \(numbers.chunked(into: 10))")
        // Output: [[1, 2, 3, 4, 5, 6, 7]]
    }
}
#endif
