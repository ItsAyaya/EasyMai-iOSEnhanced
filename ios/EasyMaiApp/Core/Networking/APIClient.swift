import Foundation

enum APIEnvironment {
    case production
    case proxy
    var baseURL: URL {
        switch self {
        case .production:
            return URL(string: "https://diving-fish.com")!
        case .proxy:
            return URL(string: "https://your-proxy.example.com")!
        }
    }
}

struct Endpoint {
    var path: String
    var method: String = "GET"
    var query: [String:String] = [:]
    var headers: [String:String] = [:]
    var body: Data? = nil
}

enum NetworkError: Error {
    case invalidResponse
    case httpStatus(Int, String?)
}

final class APIClient {
    let env: APIEnvironment
    let session: URLSession
    let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    init(env: APIEnvironment, session: URLSession = .shared) {
        self.env = env
        self.session = session
    }

    func send<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T {
        var components = URLComponents(url: env.baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: false)!
        if !endpoint.query.isEmpty {
            components.queryItems = endpoint.query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        var request = URLRequest(url: components.url!)
        request.httpMethod = endpoint.method
        request.httpBody = endpoint.body
        endpoint.headers.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw NetworkError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            throw NetworkError.httpStatus(http.statusCode, String(data: data, encoding: .utf8))
        }
        return try decoder.decode(T.self, from: data)
    }

    /// Raw request variant returning data + HTTPURLResponse for header access (e.g., Set-Cookie / ETag)
    func sendRaw(_ endpoint: Endpoint) async throws -> (Data, HTTPURLResponse) {
        var components = URLComponents(url: env.baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: false)!
        if !endpoint.query.isEmpty {
            components.queryItems = endpoint.query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        var request = URLRequest(url: components.url!)
        request.httpMethod = endpoint.method
        request.httpBody = endpoint.body
        endpoint.headers.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw NetworkError.invalidResponse }
        return (data, http)
    }
}
