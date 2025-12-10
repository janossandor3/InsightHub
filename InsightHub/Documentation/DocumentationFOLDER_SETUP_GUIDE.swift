//
//  FOLDER_SETUP_GUIDE.swift
//  InsightHub - Mappa Struktúra Létrehozási Útmutató
//
//  Created by Jani on 12/9/25.
//

/*
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║                                                               ║
 ║          📁 XCODE MAPPA STRUKTÚRA LÉTREHOZÁSA                ║
 ║                                                               ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 
 🎯 CÉLUNK:
 ═══════════════════════════════════════════════════════════════
 
 A projekt fájlok jelenleg a gyökér mappában vannak keverve.
 Létre kell hoznunk egy tiszta mappa hierarchiát, amely tükrözi
 az MVVM architektúra rétegeit.
 
 
 📂 LÉTREHOZANDÓ MAPPA STRUKTÚRA:
 ═══════════════════════════════════════════════════════════════
 
 InsightHub/                          👈 Projekt gyökér
 │
 ├── 📱 App/                          👈 App lifecycle fájlok
 │   ├── InsightHubApp.swift
 │   └── Info.plist
 │
 ├── 🎨 Views/                        👈 SwiftUI Views
 │   ├── RootView.swift               ⬅️ IDE KERÜL
 │   ├── DashboardView.swift          ⬅️ IDE KERÜL
 │   │
 │   ├── iPhone/                      (később létrehozod)
 │   ├── iPad/                        (később létrehozod)
 │   └── Shared/                      (később létrehozod)
 │
 ├── 🎬 ViewModels/                   👈 @MainActor ViewModels
 │   └── README.swift                 ⬅️ IDE KERÜL
 │   (később: DashboardViewModel.swift)
 │
 ├── ⚙️ Services/                     👈 Business Logic
 │   └── README.swift                 ⬅️ IDE KERÜL
 │   (később: DataService.swift, CacheService.swift)
 │
 ├── 📦 Models/                       👈 Data Models
 │   └── README.swift                 ⬅️ IDE KERÜL
 │   (később: User.swift, Product.swift, stb.)
 │
 ├── 🌐 Networking/                   👈 Network Layer
 │   └── README.swift                 ⬅️ IDE KERÜL
 │   (később: APIClient.swift, Endpoint.swift)
 │
 ├── 🛠️ Utilities/                    👈 Helpers (később)
 │   ├── Extensions/
 │   └── Helpers/
 │
 ├── 📚 Documentation/                👈 Projekt dokumentáció
 │   ├── PROJECT_STRUCTURE.swift      ⬅️ ÚJ FÁJL
 │   └── STEP_01_SUMMARY.swift        ⬅️ IDE KERÜL
 │
 ├── 🎨 Resources/                    👈 Assets (már létezik)
 │   └── Assets.xcassets
 │
 └── 🧪 Tests/                        👈 Test targets
     ├── InsightHubTests/
     └── InsightHubUITests/
 
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║              📋 LÉPÉSRŐL LÉPÉSRE ÚTMUTATÓ                    ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 
 1️⃣  MAPPA CSOPORTOK LÉTREHOZÁSA XCODE-BAN
 ═══════════════════════════════════════════════════════════════
 
 A. Nyisd meg az Xcode Project Navigator-t (⌘1)
 
 B. Keresd meg az "InsightHub" mappát a projekt fában
    (ne a projekt neve, hanem a sárga mappa ikon)
 
 C. Jobb klikk az "InsightHub" mappán
 
 D. Válaszd: "New Group" (vagy ⌥⌘N)
 
 E. Nevezd el az új csoportot: "Views"
 
 F. Ismételd meg a C-E lépéseket a következő mappákkal:
    ✅ ViewModels
    ✅ Services
    ✅ Models
    ✅ Networking
    ✅ Documentation
    ✅ Utilities (opcionális, később használjuk)
 
 
 💡 FONTOS MEGJEGYZÉSEK:
 ───────────────────────────────────────────────────────────────
 
 - Xcode-ban a "Group" = logikai mappa (projekt szervezés)
 - "Folder Reference" = fizikai mappa (fájlrendszerben is)
 - Mi most Group-okat használunk (ez a szokványos)
 - A mappák színe sárga lesz (nem kék, mint a folder reference)
 
 
 2️⃣  FÁJLOK ÁTHELYEZÉSE A MAPPÁKBA
 ═══════════════════════════════════════════════════════════════
 
 Most mozgasd át a már létező fájlokat a megfelelő mappákba:
 
 A. Views MAPPA:
    □ Húzd be: ViewsRootView.swift → Views/
    □ Nevezd át: "RootView.swift"-re (töröld a "Views" prefix-et)
    □ Húzd be: ViewsDashboardView.swift → Views/
    □ Nevezd át: "DashboardView.swift"-re
 
 B. ViewModels MAPPA:
    □ Húzd be: ViewModelsREADME.swift → ViewModels/
    □ Nevezd át: "README.swift"-re
 
 C. Services MAPPA:
    □ Húzd be: ServicesREADME.swift → Services/
    □ Nevezd át: "README.swift"-re
 
 D. Models MAPPA:
    □ Húzd be: ModelsREADME.swift → Models/
    □ Nevezd át: "README.swift"-re
 
 E. Networking MAPPA:
    □ Húzd be: NetworkingREADME.swift → Networking/
    □ Nevezd át: "README.swift"-re
 
 F. Documentation MAPPA:
    □ Húzd be: DocumentationSTEP_01_SUMMARY.swift → Documentation/
    □ Nevezd át: "STEP_01_SUMMARY.swift"-re
    □ Mozgasd ide a PROJECT_STRUCTURE.swift fájlt is (ha létezik)
 
 G. App MAPPA (Opcionális, de ajánlott):
    □ Hozz létre egy "App" mappát
    □ Húzd be: InsightHubApp.swift → App/
 
 
 💡 FÁJL ÁTNEVEZÉS XCODE-BAN:
 ───────────────────────────────────────────────────────────────
 
 1. Kattints a fájlra
 2. Nyomd meg az Enter-t (vagy kattints kétszer lassan)
 3. Írd be az új nevet
 4. Enter
 
 
 3️⃣  ELLENŐRZÉS
 ═══════════════════════════════════════════════════════════════
 
 Build-eld a projektet (⌘B) és ellenőrizd:
 
 ✅ Nincsenek fordítási hibák
 ✅ Az import statement-ek működnek
 ✅ Az előnézet (Preview) működik
 ✅ Az app elindul
 
 
 4️⃣  VÉGSŐ PROJEKT STRUKTÚRA ELLENŐRZÉSE
 ═══════════════════════════════════════════════════════════════
 
 Az Xcode-ban most így kell kinéznie a bal oldali navigátornak:
 
 📁 InsightHub (projekt gyökér)
   📂 App
     📄 InsightHubApp.swift
   📂 Views
     📄 RootView.swift
     📄 DashboardView.swift
   📂 ViewModels
     📄 README.swift
   📂 Services
     📄 README.swift
   📂 Models
     📄 README.swift
   📂 Networking
     📄 README.swift
   📂 Documentation
     📄 PROJECT_STRUCTURE.swift
     📄 STEP_01_SUMMARY.swift
     📄 FOLDER_SETUP_GUIDE.swift
   📂 Resources
     📂 Assets.xcassets
   📂 Tests
     📂 InsightHubTests
     📂 InsightHubUITests
 
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║                  🎯 ALTERNATÍV MÓDSZER                       ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 Ha a fájlok prefix-ekkel lettek létrehozva (pl. ViewsRootView.swift),
 itt van egy gyorsabb módszer:
 
 1. MAPPÁK LÉTREHOZÁSA:
    Hozd létre az összes mappát a fenti útmutató szerint
 
 2. FÁJLOK TÖRLÉSE ÉS ÚJRA LÉTREHOZÁSA:
    - Töröld a prefix-es fájlokat az Xcode-ból
    - A kódot másold ki előtte
    - Hozz létre új fájlt a megfelelő mappában
    - Illeszd be a kódot
 
 3. VAGY HASZNÁLD AZ XCODE REFACTOR-T:
    - Jobb klikk a fájlon
    - Rename (ha változtatni akarod a nevet)
    - Drag & Drop a megfelelő mappába
 
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║                    ⚠️ GYAKORI HIBÁK                          ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 ❌ "File not found" hiba:
    → Ellenőrizd, hogy a fájl tényleg a projekt részét képezi
    → Build Phases → Compile Sources-ban legyen benne
 
 ❌ A fájl nem látszik a mappában:
    → Lehet, hogy csak logikailag költözött, de fizikailag nem
    → Delete → Remove Reference
    → Add Files to Project → válaszd ki a fájlt
 
 ❌ Duplikált fájlok:
    → Show in Finder-rel ellenőrizd a fizikai elhelyezkedést
    → Törölj minden duplikátumot
 
 ❌ Preview nem működik:
    → Clean Build Folder (⌘⇧K)
    → Rebuild (⌘B)
 
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║                   ✅ ELLENŐRZŐ LISTA                         ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 Menj végig ezen a listán mielőtt tovább lépsz:
 
 □ Views mappa létrehozva
 □ ViewModels mappa létrehozva
 □ Services mappa létrehozva
 □ Models mappa létrehozva
 □ Networking mappa létrehozva
 □ Documentation mappa létrehozva
 □ RootView.swift a Views mappában
 □ DashboardView.swift a Views mappában
 □ README.swift fájlok a megfelelő mappákban
 □ Dokumentációs fájlok a Documentation mappában
 □ Projekt build-el (⌘B)
 □ App elindul a szimulátorban
 □ Nincs fordítási hiba
 
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║                 🚀 HA MINDEN KÉSZ                            ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 Gratulálok! A projekt struktúra most már professzionálisan
 szervezett. Készen állsz a 2. lépésre: Models és Networking
 implementálása.
 
 Add a jelt, és folytatjuk! 💪
 
 */
