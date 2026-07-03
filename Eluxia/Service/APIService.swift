//
//  APIService.swift
//  Eluxia
//
//  Created by admin on 19/8/25.
//

import Foundation
import Combine

enum APIEnvironment {
    case development
    case staging
    case production

    var baseURL: URL {
        switch self {
        case .development:
            return URL(string: "https://api-dev.eluxia.org/api/v1/")!
        case .staging:
           return URL(string: "https://api-stg.eluxia.org/api/v1/")!
        case .production:
            return URL(string: "https://api.kfly9.com/api/v1/")!
        }
    }
}


enum APIAuthEnvironment {
    case development
    case staging
    case production

    var baseURLAuthen: URL {
        switch self {
        case .development:
            return URL(string: "https://api-dev.eluxia.org/api/v1/")!
        case .staging:
            return URL(string: "https://api-stg.eluxia.org/api/v1/")!
        case .production:
            return URL(string: "https://api.kfly9.com/api/v1/")!
        }
    }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    
    init<T: Encodable>(_ wrapped: T) {
        _encode = wrapped.encode
    }
    
    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}


struct Resource<T: Decodable> {
    let path: String
    let method: HTTPMethod
    let body: AnyEncodable?   // ✅ dùng wrapper
    let authorized: Bool
    let headers: [String: String]
    let queryItems: [URLQueryItem]?
    
    init(path: String,
         method: HTTPMethod,
         body: Encodable? = nil,
         authorized: Bool = false,
         headers: [String: String] = [:],
         queryItems: [URLQueryItem]? = nil)
    
    {
        self.path = path
        self.method = method
        if let body = body {
            self.body = AnyEncodable(body)   // ✅ wrap ngay từ đây
        } else {
            self.body = nil
        }
        self.authorized = authorized
        self.headers = headers
        self.queryItems = queryItems
    }
}

enum APIError: Error, LocalizedError {
    case api(CommonAPIErrorDTO)
    case unauthorized
    case notFound
    case serverError
    case decodingError
    case custom(String)
    
    var errorDescription: String? {
        
        switch self {
        case .api(let dto): return dto.resolvedMessage
        case .unauthorized: return "Unauthorized (401)"
        case .notFound: return "Not Found (404)"
        case .serverError: return "Server Error (5xx)"
        case .decodingError: return "Decoding Failed"
        case .custom(let message): return message
        }
    }
}

enum APIErrorCode: String {
    case tokenInvalidOrExpired = "TOKEN_INVALID_OR_EXPIRED"
    case sessionInvalidOrExpired = "SESSION_INVALID_OR_EXPIRED"
    case deviceNotTrusted = "DEVICE_NOT_TRUSTED"
    case deviceSessionRequired = "DEVICE_SESSION_REQUIRED"
    
}

actor APIService {
    static let shared = APIService(environment: .staging, authEnvironment: .staging)
   // static let shared = APIService(environment: .development, authEnvironment: .development)
    private let environment: APIEnvironment
    private let authEnvironment: APIAuthEnvironment
    
    init(environment: APIEnvironment,authEnvironment: APIAuthEnvironment) {
        self.environment = environment
        self.authEnvironment = authEnvironment
    }
    
    private func makeSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.waitsForConnectivity = true
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        return URLSession(configuration: config)
    }
    
    // Lấy baseURL cho API thông thường
       private func getBaseURL() -> URL {
           return environment.baseURL
       }

       // Lấy baseURL cho API xác thực
       private func getBaseURLAuthen() -> URL {
           return authEnvironment.baseURLAuthen
       }
    
    private func buildRequest(_ resource: Resource<some Decodable>,useAuthen: Bool = false) async -> URLRequest {
        
        let sessionId = await DeviceSessionManager.shared.getSessionId()

        print("🔍 SESSION CHECK:", sessionId ?? "NIL")
        let token = await TokenManager.shared.getAccessToken()
        print("🔍 TOKEN CHECK:", token != nil)
        
        // 1) Base
       // let baseURL = environment.baseURL
        let baseURL = useAuthen ? getBaseURLAuthen() : getBaseURL()

        // 2) Nếu path có '?', tách path & query trong path
        let parts = resource.path.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        let pathPart = String(parts.first ?? "")
        let queryInPath = parts.count > 1 ? String(parts[1]) : nil

        // 3) Nối path
        let urlNoQuery = baseURL.appendingPathComponent(pathPart)

        // 4) Gắn query qua URLComponents
        var components = URLComponents(url: urlNoQuery, resolvingAgainstBaseURL: false)!
        var merged: [URLQueryItem] = []

        if let queryInPath, !queryInPath.isEmpty {
            let itemsFromPath = queryInPath
                .split(separator: "&")
                .compactMap { pair -> URLQueryItem? in
                    let kv = pair.split(separator: "=", maxSplits: 1)
                    guard kv.count >= 1 else { return nil }
                    let name = String(kv[0])
                    let value = kv.count == 2 ? String(kv[1]) : nil
                    return URLQueryItem(name: name, value: value)
                }
            merged.append(contentsOf: itemsFromPath)
        }

        if let extra = resource.queryItems, !extra.isEmpty {
            var dict: [String: URLQueryItem] = [:]
            for it in merged { dict[it.name] = it }
            for it in extra { dict[it.name] = it } // override theo key
            merged = Array(dict.values)
        }

        if !merged.isEmpty { components.queryItems = merged }

        var request = URLRequest(url: components.url!)
        request.httpMethod = resource.method.rawValue

        request.addValue("application/json", forHTTPHeaderField: "Accept")
        request.addValue("en", forHTTPHeaderField: "Accept-Language")
        request.addValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
       
        if resource.authorized, let token = await TokenManager.shared.getAccessToken() {
            request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            print("➡️ Header-Authorization" ,"Bearer \(token)")
        }
        
        // ✅ DEVICE SESSION (POSTMAN EQUIVALENT)
         let deviceId = DeviceUUIDManager.shared.uuid
            request.addValue(deviceId, forHTTPHeaderField: "X-Device-Id")
            print("➡️ Header X-Device-Id:", deviceId)
        
        if let sessionId = await DeviceSessionManager.shared.getSessionId() {
            request.addValue(sessionId, forHTTPHeaderField: "X-Device-Session")
            print("➡️ Header X-Device-Session:", sessionId)
        }
        
        resource.headers.forEach { request.addValue($1, forHTTPHeaderField: $0) }

        if let body = resource.body {
            do { request.httpBody = try body.toJSONData() } catch { print("❌ Encode body failed:", error) }
        }

        // ===== [LOG] REQUEST =====
        let urlStr = request.url?.absoluteString ?? ""
        var headers = request.allHTTPHeaderFields ?? [:]
        if headers["Authorization"] != nil { headers["Authorization"] = "<redacted>" } // ẩn token nếu có
        print("📤 [REQUEST] \(request.httpMethod ?? "") \(urlStr)")         // [LOG]
        print("↳ Headers:", headers)                                         // [LOG]
        if let body = request.httpBody, !body.isEmpty {
            print("↳ Body:\n\(body.prettyJSONString())")                     // [LOG]
        } else {
            print("↳ Body: <empty>")                                         // [LOG]
        }
        // =========================

        return request
    }

    
    struct APIErrorPayload: Decodable {
        let code: String?
        let message: String?
    }
    

    func request<T: Decodable>(_ resource: Resource<T>, useAuthen: Bool = false) async throws -> T {
        let session = makeSession()
        var request = await buildRequest(resource, useAuthen: useAuthen)

        var attempt = 0
        let maxRetry = 2   // 👉 retry 2 lần là đủ (Traveloka cũng tầm này)

        while true {
            do {
                let (data, response) = try await session.data(for: request)

                // ===== [LOG] RESPONSE =====
                if let http = response as? HTTPURLResponse {
                    print("📥 [RESPONSE] \(http.statusCode) \(http.url?.absoluteString ?? "")")
                }
                if !data.isEmpty {
                    print("↳ Body:\n\(data.prettyJSONString())")
                } else {
                    print("↳ Body: <empty>")
                }
                // ==========================

                guard let http = response as? HTTPURLResponse else {
                    throw APIError.custom("Invalid response")
                }

                switch http.statusCode {

                // ================= SUCCESS =================
                case 200...299:
                    do {
                        return try JSONDecoder().decode(T.self, from: data)
                    } catch {
                        if let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data),
                           let message = apiError.errors?.first?.localizedMessage {
                            throw APIError.custom(message)
                        }
                        throw APIError.decodingError
                    }

                // ================= 401 =================
                case 401:
                    if let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {

                        if apiError.code == APIErrorCode.deviceSessionRequired.rawValue {
                            print("⛔ DEVICE_SESSION_REQUIRED")

                            try await AuthFlowLock.shared.run {
                                let vm = await AuthChallengeViewModel()
                             //  await vm.runDeviceAuthFlowSession()
                                await vm.runDeviceAuthFlowSessionAffterLogout()

                                guard await DeviceSessionManager.shared.getSessionId() != nil else {
                                    throw APIError.unauthorized
                                }
                            }

                            request = await buildRequest(resource, useAuthen: useAuthen)
                            continue // 🔥 retry luôn
                        }

                        if apiError.code == APIErrorCode.deviceNotTrusted.rawValue {
                            print("🆕 DEVICE_NOT_TRUSTED")

                            try await AuthFlowLock.shared.run {
                                let vm = await AuthChallengeViewModel()
                                await vm.runFirstInstallFlowIfNeeded()
                               

                                guard await DeviceSessionManager.shared.getSessionId() != nil else {
                                    throw APIError.unauthorized
                                }
                            }

                            request = await buildRequest(resource, useAuthen: useAuthen)
                            continue
                        }

                        if apiError.code == APIErrorCode.tokenInvalidOrExpired.rawValue {
                            print("🔁 TOKEN_INVALID_OR_EXPIRED")

                            try await AuthFlowLock.shared.run {
                                try await AuthTokenRefresher.shared.refreshToken()

                                guard await TokenManager.shared.getAccessToken() != nil else {
                                    throw APIError.unauthorized
                                }
                            }

                            request = await buildRequest(resource, useAuthen: useAuthen)
                            continue
                        }

                        if apiError.code == APIErrorCode.sessionInvalidOrExpired.rawValue {
                            print("⛔ SESSION_INVALID_OR_EXPIRED")

                            try await AuthFlowLock.shared.run {
                               // await DeviceSessionManager.shared.clear()
                               // await TokenManager.shared.clearTokens()

                                let vm = await AuthChallengeViewModel()
                                await vm.runDeviceAuthFlowSessionAffterLogout()

                                guard await TokenManager.shared.getAccessToken() != nil,
                                      await DeviceSessionManager.shared.getSessionId() != nil
                                else {
                                    throw APIError.unauthorized
                                }
                            }
                            
                            await MainActor.run {
                                   SessionManager.shared.sessionExpired()
                               }

                            request = await buildRequest(resource, useAuthen: useAuthen)
                            continue
                        }

                        throw APIError.custom(apiError.localizedMessage ?? "Unauthorized")
                    }

                    throw APIError.unauthorized

                // ================= 4xx =================
                case 400...499:
                    if let dto = try? JSONDecoder().decode(CommonAPIErrorDTO.self, from: data) {

                        if http.statusCode == 409,
                           dto.code == "DEVICE_ALREADY_REGISTERED" {
                            let msg = dto.localizedMessage ?? dto.message ?? "Device already registered"
                            throw APIError.custom(msg)
                        }

                        throw APIError.api(dto)
                    }

                    if let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data),
                       let msg = apiError.errors?.first?.localizedMessage {
                        throw APIError.custom(msg)
                    }

                    throw APIError.custom("Client error \(http.statusCode)")

                // ================= 5xx =================
                case 500...599:
                    if let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data),
                       let message = apiError.errors?.first?.localizedMessage {
                        throw APIError.custom(message)
                    }

                    throw APIError.serverError

                default:
                    let raw = String(data: data, encoding: .utf8) ?? "Unknown error"
                    throw APIError.custom(raw)
                }

            } catch {
                // ================= RETRY NETWORK =================
                if let urlError = error as? URLError {
                    switch urlError.code {
                    case .notConnectedToInternet,
                         .networkConnectionLost,
                         .timedOut,
                         .cannotFindHost,
                         .cannotConnectToHost:

                        if attempt < maxRetry {
                            attempt += 1
                            print("🔁 Retry API... attempt \(attempt)")

                            try await Task.sleep(nanoseconds: 500_000_000) // 0.5s
                            continue
                        } else {
                            print("❌ Retry failed after \(attempt) attempts")
                        }

                    default:
                        break
                    }
                }

                // ❌ lỗi thật → throw ra ngoài
                throw error
            }
        }
    }
    
    
}

extension Encodable {
    func toJSONData() throws -> Data {
        return try JSONEncoder().encode(self)
    }
}

                
// [LOG] Pretty JSON helper
extension Data {
    func prettyJSONString() -> String {
        if let obj = try? JSONSerialization.jsonObject(with: self),
           let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted]),
           let str = String(data: data, encoding: .utf8) {
            return str
        }
        return String(data: self, encoding: .utf8) ?? ""
    }
}
