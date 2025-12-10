//
//  NetworkError.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Network Error
/// Hálózati hibák típusbiztos kezelése
/// LocalizedError protocol: felhasználóbarát hibaüzenetek
enum NetworkError: LocalizedError {
    
    // MARK: - Error Cases
    
    /// Érvénytelen URL
    case invalidURL
    
    /// Hálózati kérés sikertelen (timeout, connection, stb.)
    case requestFailed(Error)
    
    /// Érvénytelen válasz a szervertől
    case invalidResponse
    
    /// HTTP státusz kód hiba (4xx, 5xx)
    case httpError(statusCode: Int)
    
    /// JSON dekódolás sikertelen
    case decodingFailed(Error)
    
    /// Nincs internet kapcsolat
    case noInternetConnection
    
    /// Szerver nem elérhető
    case serverUnavailable
    
    /// Timeout (túl sokáig tart a válasz)
    case timeout
    
    /// Ismeretlen hiba
    case unknown(Error)
    
    // MARK: - LocalizedError Protocol
    
    /// Felhasználóbarát hibaüzenet
    /// Ez jelenik meg az UI-ban, ha hibát mutatunk
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Érvénytelen URL cím"
            
        case .requestFailed(let error):
            return "Hálózati kérés sikertelen: \(error.localizedDescription)"
            
        case .invalidResponse:
            return "Érvénytelen válasz a szervertől"
            
        case .httpError(let statusCode):
            return "Szerver hiba (HTTP \(statusCode)): \(httpStatusMessage(statusCode))"
            
        case .decodingFailed(let error):
            return "Adatok feldolgozása sikertelen: \(error.localizedDescription)"
            
        case .noInternetConnection:
            return "Nincs internet kapcsolat. Ellenőrizd a hálózati beállításokat."
            
        case .serverUnavailable:
            return "A szerver jelenleg nem elérhető. Próbáld újra később."
            
        case .timeout:
            return "A kérés időtúllépés miatt megszakadt. Ellenőrizd a kapcsolatot."
            
        case .unknown(let error):
            return "Ismeretlen hiba: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Helper Methods
    
    /// HTTP státusz kód emberi nyelven
    private func httpStatusMessage(_ code: Int) -> String {
        switch code {
        case 400:
            return "Hibás kérés"
        case 401:
            return "Nincs hozzáférésed"
        case 403:
            return "Tiltott művelet"
        case 404:
            return "Az erőforrás nem található"
        case 500:
            return "Belső szerver hiba"
        case 502:
            return "Rossz gateway"
        case 503:
            return "Szolgáltatás nem elérhető"
        default:
            return "Hiba történt"
        }
    }
}

// MARK: - Architecture Notes
/*
 🛡️ NetworkError Design Decisions:
 
 1. Enum vs Class:
    ✅ Enum = Type safety
    - Exhaustive switch (compiler warning)
    - Nem lehet invalid state
    - Value type (Sendable)
 
 2. Associated Values:
    - További kontextus a hibához
    - Eredeti error lánc megőrzése
    - Debugging információ
 
 3. LocalizedError Protocol:
    - errorDescription: User-friendly üzenetek
    - Könnyen megjeleníthetők Alert-ben
    - Lokalizálhatók (később .strings fájlokkal)
 
 4. Sendable Compliance:
    - Enum automatikusan Sendable
    - Biztonságosan átadható Task-ok között
    - Swift Concurrency requirement
 
 🎯 Error Handling Stratégia:
 
 Layer 1: Low-level error (URLSession)
    ↓
 Layer 2: NetworkError (ez az enum)
    ↓
 Layer 3: Service layer (cache/retry)
    ↓
 Layer 4: ViewModel (UI-friendly message)
    ↓
 Layer 5: View (Alert/Banner megjelenítés)
 
 💡 Best Practices:
 
 - Mindig add meg a kontextust (associated values)
 - User-friendly üzenetek (ne technikai zsargon)
 - Lokalizálható szövegek
 - Log a teljes error stack-et debugging-hoz
 
 🔗 Használat példa:
 
 do {
     let data = try await apiClient.fetch()
 } catch let error as NetworkError {
     // Típusbiztos error handling
     print(error.errorDescription ?? "Error")
 }
 */

// MARK: - Error Conversion Helpers
extension NetworkError {
    /// URLError konvertálása NetworkError-rá
    /// URLSession hibáit alakítja felhasználóbarát hibaüzenetté
    static func from(urlError: URLError) -> NetworkError {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost:
            return .noInternetConnection
            
        case .timedOut:
            return .timeout
            
        case .cannotConnectToHost, .cannotFindHost:
            return .serverUnavailable
            
        case .badURL:
            return .invalidURL
            
        default:
            return .requestFailed(urlError)
        }
    }
    
    /// HTTP URLResponse validálása
    /// Sikeres státuszkód: 200-299
    static func validateResponse(_ response: URLResponse?) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        // 200-299 = Success
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.httpError(statusCode: httpResponse.statusCode)
        }
    }
}

// MARK: - Preview & Testing Support
#if DEBUG
extension NetworkError {
    /// Teszteléshez használható mock hibák
    static let mockErrors: [NetworkError] = [
        .invalidURL,
        .requestFailed(URLError(.badURL)),
        .invalidResponse,
        .httpError(statusCode: 404),
        .decodingFailed(DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Mock"))),
        .noInternetConnection,
        .serverUnavailable,
        .timeout
    ]
}
#endif
