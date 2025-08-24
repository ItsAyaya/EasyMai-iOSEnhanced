import Foundation

actor AuthService {
    private let api: APIClient
    @MainActor @Published private(set) var jwtToken: String?

    init(api: APIClient) { self.api = api }

    struct LoginBody: Codable { let username: String; let password: String }
    struct LoginResponse: Decodable { let message: String? }

    func login(username: String, password: String) async throws {
        let bodyObj = LoginBody(username: username, password: password)
        let body = try JSONEncoder().encode(bodyObj)
        let ep = Endpoint(path: "/api/maimaidxprober/login", method: "POST", headers: ["Content-Type":"application/json"], body: body)
        let (data, http) = try await api.sendRaw(ep)
        let message = (try? JSONDecoder().decode(LoginResponse.self, from: data).message) ?? ""
        guard (200..<300).contains(http.statusCode), message.contains("成功") else { throw AuthError.loginFailed }
        // Extract jwt_token from Set-Cookie
        if let setCookie = http.value(forHTTPHeaderField: "Set-Cookie") {
            if let token = Self.extractJwt(from: setCookie) {
                await MainActor.run { self.jwtToken = token }
                return
            }
        }
        // Fallback: body may contain token (某些代理包装后)
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let tk = json["token"] as? String {
            await MainActor.run { self.jwtToken = tk }
        } else {
            throw AuthError.missingToken
        }
    }

    private static func extractJwt(from setCookie: String) -> String? {
        // Example: jwt_token=xxxxxx; Path=/; Expires=...
        let parts = setCookie.split(separator: ';')
        if let first = parts.first(where: { $0.trimmingCharacters(in: .whitespaces).hasPrefix("jwt_token=") }) {
            return first.split(separator: '=').dropFirst().joined()
        }
        return nil
    }

    enum AuthError: Error { case loginFailed, missingToken }
}

final class AuthViewModel: ObservableObject {
    @Published var username = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var error: String?
    @Published var loggedIn = false

    private let authService: AuthService

    init(authService: AuthService) { self.authService = authService }

    @MainActor
    func submit() async {
        isLoading = true; error = nil
        do {
            try await authService.login(username: username, password: password)
            loggedIn = true
        } catch {
            self.error = "登录失败"
        }
        isLoading = false
    }
}
