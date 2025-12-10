//
//  README.md - Networking Folder
//  InsightHub
//
//  Created by Jani on 12/9/25.
//

/*
 🌐 NETWORKING MAPPA
 
 🎯 Cél:
 A Networking mappa tartalmazza az összes low-level hálózati
 kommunikációhoz szükséges komponenst. Itt történik az API
 endpoint-ok definiálása, HTTP kérések küldése, és a válaszok
 dekódolása.
 
 📋 Tartalom:
 
 1. APIClient
    - Központi hálózati client
    - URLSession wrapper async/await support-tal
    - Generic request/response handling
 
 2. Endpoint Definitions
    - API endpoint-ok típusbiztos reprezentációja
    - URL building
    - HTTP method, headers, parameters
 
 3. Network Models
    - API-specifikus request/response modellek
    - Error types
    - Status code handling
 
 🏗️ Networking Layer Architektúra:
 
 ┌─────────────────────────────────────────┐
 │         Service Layer                   │
 │   let users = try await                 │
 │     apiClient.request(.users)           │
 └────────────────┬────────────────────────┘
                  │
                  │ async/await
                  ↓
 ┌─────────────────────────────────────────┐
 │          APIClient                      │
 │                                          │
 │  func request<T: Decodable>(            │
 │      endpoint: Endpoint                 │
 │  ) async throws -> T                    │
 │                                          │
 │  1. Build URLRequest                    │
 │  2. Send with URLSession                │
 │  3. Validate response                   │
 │  4. Decode JSON                         │
 └────────────────┬────────────────────────┘
                  │
                  │ URLSession.data()
                  ↓
 ┌─────────────────────────────────────────┐
 │       URLSession (Foundation)           │
 │   Modern async/await support            │
 └─────────────────────────────────────────┘
 
 ⚡ Swift Concurrency a Networking rétegben:
 
 ```swift
 struct APIClient {
     // URLSession már natívan támogatja az async/await-et iOS 15+
     func request<T: Decodable>(
         endpoint: Endpoint,
         responseType: T.Type
     ) async throws -> T {
         // 1. Build request
         let request = try endpoint.asURLRequest()
         
         // 2. Async network call
         let (data, response) = try await URLSession.shared.data(for: request)
         
         // 3. Validate
         try validateResponse(response)
         
         // 4. Decode
         let decoder = JSONDecoder()
         return try decoder.decode(T.self, from: data)
     }
 }
 ```
 
 🎯 Endpoint Pattern:
 
 Type-safe endpoint definíciók enum-mal:
 
 ```swift
 enum Endpoint {
     case users
     case user(id: Int)
     case products
     case statistics
     
     var path: String {
         switch self {
         case .users:
             return "/users"
         case .user(let id):
             return "/users/\(id)"
         case .products:
             return "/products"
         case .statistics:
             return "/stats"
         }
     }
     
     var method: HTTPMethod {
         switch self {
         case .users, .user, .products, .statistics:
             return .get
         }
     }
     
     func asURLRequest() throws -> URLRequest {
         let baseURL = "https://jsonplaceholder.typicode.com"
         guard let url = URL(string: baseURL + path) else {
             throw NetworkError.invalidURL
         }
         
         var request = URLRequest(url: url)
         request.httpMethod = method.rawValue
         request.setValue("application/json", forHTTPHeaderField: "Content-Type")
         
         return request
     }
 }
 ```
 
 📊 Error Handling:
 
 ```swift
 enum NetworkError: LocalizedError {
     case invalidURL
     case requestFailed
     case invalidResponse
     case decodingFailed
     case serverError(statusCode: Int)
     case noInternetConnection
     
     var errorDescription: String? {
         switch self {
         case .invalidURL:
             return "Érvénytelen URL"
         case .requestFailed:
             return "A kérés sikertelen volt"
         case .invalidResponse:
             return "Érvénytelen válasz a szervertől"
         case .decodingFailed:
             return "Nem sikerült feldolgozni a választ"
         case .serverError(let code):
             return "Szerver hiba: \(code)"
         case .noInternetConnection:
             return "Nincs internet kapcsolat"
         }
     }
 }
 ```
 
 🚀 Advanced Patterns:
 
 1. Retry Logic:
 ```swift
 func requestWithRetry<T: Decodable>(
     endpoint: Endpoint,
     maxRetries: Int = 3
 ) async throws -> T {
     var lastError: Error?
     
     for attempt in 1...maxRetries {
         do {
             return try await request(endpoint: endpoint, responseType: T.self)
         } catch {
             lastError = error
             
             // Exponential backoff
             let delay = pow(2.0, Double(attempt))
             try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
         }
     }
     
     throw lastError ?? NetworkError.requestFailed
 }
 ```
 
 2. Cancellation Support:
 ```swift
 func request<T: Decodable>(
     endpoint: Endpoint
 ) async throws -> T {
     // Task.checkCancellation() dobja a CancellationError-t
     try Task.checkCancellation()
     
     let request = try endpoint.asURLRequest()
     
     // URLSession.data automatikusan cancelled lesz
     // ha a Task cancelled
     let (data, response) = try await URLSession.shared.data(for: request)
     
     try Task.checkCancellation()
     
     return try JSONDecoder().decode(T.self, from: data)
 }
 ```
 
 3. Request Logging:
 ```swift
 func request<T: Decodable>(
     endpoint: Endpoint
 ) async throws -> T {
     let request = try endpoint.asURLRequest()
     
     print("🌐 Request: \(request.httpMethod ?? "GET") \(request.url?.absoluteString ?? "")")
     
     let startTime = Date()
     let (data, response) = try await URLSession.shared.data(for: request)
     let duration = Date().timeIntervalSince(startTime)
     
     print("✅ Response: \(duration)s, \(data.count) bytes")
     
     return try JSONDecoder().decode(T.self, from: data)
 }
 ```
 
 🧪 Tesztelhetőség:
 
 - Protocol-alapú APIClient (könnyű mockolni)
 - URLProtocol használata network stubbing-hoz
 - Dependency Injection
 
 ```swift
 protocol APIClientProtocol: Sendable {
     func request<T: Decodable>(
         endpoint: Endpoint,
         responseType: T.Type
     ) async throws -> T
 }
 
 // Production
 struct APIClient: APIClientProtocol { ... }
 
 // Testing
 struct MockAPIClient: APIClientProtocol {
     var mockResponse: Any?
     
     func request<T: Decodable>(
         endpoint: Endpoint,
         responseType: T.Type
     ) async throws -> T {
         return mockResponse as! T
     }
 }
 ```
 
 📱 Platform Considerations:
 
 - URLSession natívan támogatja az async/await-et
 - Sendable protocol biztosítja a thread-safety-t
 - Automatikus cancellation Task-ok megszakításakor
 - iOS 15+ minimum deployment target
 
 🔗 Kapcsolat más rétegekkel:
 
 Services → Networking (API calls)
 Networking → Foundation (URLSession)
 Networking → Models (Codable decoding)
 */
