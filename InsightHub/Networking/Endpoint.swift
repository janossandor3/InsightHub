//
//  Endpoint.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Endpoint
/// API endpoint definíciók típusbiztos módon
/// Enum-based design: nem lehet invalid endpoint
enum Endpoint {
    
    // MARK: - Cases
    
    /// Felhasználók lekérése
    case users
    
    /// Termékek lekérése
    case products
    
    /// Statisztikák lekérése
    case statistics
    
    // MARK: - URL Building
    
    /// Base URL minden endpoint-hoz
    /// Production környezetben ezt environment variable-ből kellene beolvasni
    private var baseURL: String {
        // Mock környezetben saját URL, production-ben valós API
        "https://api.insighthub.com/v1"
    }
    
    /// Path component az endpoint-hoz
    /// Kombinálja a baseURL-lel a teljes URL-t
    var path: String {
        switch self {
        case .users:
            return "/users"
        case .products:
            return "/products"
        case .statistics:
            return "/statistics"
        }
    }
    
    /// Teljes URL az endpoint-hoz
    /// Példa: "https://api.insighthub.com/v1/users"
    var url: URL? {
        URL(string: baseURL + path)
    }
    
    // MARK: - HTTP Configuration
    
    /// HTTP method az endpoint-hoz
    /// GET: adatok lekérése
    /// POST: új adat létrehozása (később)
    /// PUT: adat módosítása (később)
    /// DELETE: adat törlése (később)
    var method: HTTPMethod {
        switch self {
        case .users, .products, .statistics:
            return .get
        }
    }
    
    /// HTTP headers
    /// Content-Type: milyen formátumú adatot küldünk/várunk
    /// Authorization: később JWT token-t lehet hozzáadni
    var headers: [String: String] {
        var headers = [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
        
        // Később: Authorization header JWT token-nel
        // if let token = AuthService.shared.token {
        //     headers["Authorization"] = "Bearer \(token)"
        // }
        
        return headers
    }
    
    // MARK: - Request Building
    
    /// URLRequest építése az endpoint konfigurációból
    /// Ez megy majd az URLSession.data() függvénybe
    func asURLRequest() throws -> URLRequest {
        // 1. URL validálás
        guard let url = url else {
            throw NetworkError.invalidURL
        }
        
        // 2. URLRequest létrehozása
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = 30 // 30 másodperc timeout
        
        // 3. Headers beállítása
        headers.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // 4. Később: POST/PUT esetén a body is ide kerül
        // request.httpBody = try? JSONEncoder().encode(bodyData)
        
        return request
    }
}

// MARK: - HTTP Method
/// HTTP metódusok enum-ja
/// String raw value: könnyen használható URLRequest-tel
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

// MARK: - Architecture Notes
/*
 🏗️ Endpoint Design Pattern Benefits:
 
 1. Type Safety:
    ✅ Nem lehet typo-s URL
    ✅ Compiler time ellenőrzés
    ✅ Autocomplete support
    
    // Rossz:
    let url = "htps://api.com/usres" // typo, runtime hiba!
    
    // Jó:
    let request = try Endpoint.users.asURLRequest() // compile-time safe
 
 2. Centralizáció:
    ✅ Minden endpoint egy helyen
    ✅ Könnyű karbantartás
    ✅ Base URL egyszerűen cserélhető (dev/staging/prod)
 
 3. Configuration:
    ✅ Headers minden endpoint-hoz
    ✅ Method automatikusan helyes
    ✅ Timeout egyetlen helyen állítható
 
 4. Testability:
    ✅ Mock endpoint-ok könnyű
    ✅ Unit tesztelhető
    ✅ Integration test-ekhez változtatható base URL
 
 🎯 Használat példa:
 
 // Service layer-ben:
 let request = try Endpoint.users.asURLRequest()
 let (data, response) = try await URLSession.shared.data(for: request)
 let users = try JSONDecoder().decode([User].self, from: data)
 
 🔮 Jövőbeli bővítések:
 
 - Query parameters: .users(limit: 10, offset: 0)
 - Path parameters: .user(id: 123)
 - Request body: .createUser(userData)
 - Authentication: JWT token automatikus hozzáadása
 - Environment switching: dev/staging/production
 
 💡 Miért enum?
 
 - Exhaustive switch
 - Associated values path parameters-hez
 - Namespace (Endpoint.users, nem csak "users")
 - Sendable compliance
 */

// MARK: - Development Support
#if DEBUG
extension Endpoint {
    /// Mock endpoint teszteléshez
    /// Base URL override fejlesztési környezethez
    var mockBaseURL: String {
        "https://mock-api.insighthub.com/v1"
    }
    
    /// Debug információ az endpoint-ról
    var debugDescription: String {
        """
        Endpoint: \(self)
        Method: \(method.rawValue)
        Path: \(path)
        URL: \(url?.absoluteString ?? "Invalid URL")
        Headers: \(headers)
        """
    }
}
#endif
