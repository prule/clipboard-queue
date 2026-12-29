import Foundation

/// One submission to the Google Form that every app shares (`docs/rules/rules/app.md`).
struct Feedback: Sendable {
    let message: String
    let email: String
    let version: String
    let build: String

    /// `info` is the app bundle's Info.plist. There is none under `swift run`, hence "unknown".
    init(message: String, email: String, info: [String: Any]) {
        self.message = message
        self.email = email
        version = info["CFBundleShortVersionString"] as? String ?? "unknown"
        build = info["CFBundleVersion"] as? String ?? "unknown"
    }

    /// The form answered, but did not accept the submission.
    struct Refused: LocalizedError, Equatable {
        let status: Int
        var errorDescription: String? { "Google Forms answered with status \(status)." }
    }

    var isBlank: Bool { message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var request: URLRequest {
        var request = URLRequest(url: Self.formURL)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data(formBody.utf8)
        return request
    }

    func send(using session: URLSession = .shared) async throws {
        let (_, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200..<300).contains(http.statusCode) else { throw Refused(status: http.statusCode) }
    }

    private static let formURL: URL = {
        let form = "1FAIpQLSeps5i99iOC_4nUHMjV1UN_5wZwYiBmNUn2GZkFKftdfCaUJw"
        guard let url = URL(string: "https://docs.google.com/forms/d/e/\(form)/formResponse") else {
            preconditionFailure("The feedback form's URL is not valid")
        }
        return url
    }()

    private var formBody: String {
        [
            ("entry.1110684748", "Clipboard Queue"),
            ("entry.453646121", version),
            ("entry.728029446", build),
            ("entry.1447915239", message),
            ("entry.1551617301", email),
        ]
        .map { "\($0)=\(Self.encode($1))" }
        .joined(separator: "&")
    }

    /// Percent-encodes every byte but RFC 3986's unreserved characters, so `+`, `&` and `=` in a message survive.
    private static func encode(_ value: String) -> String {
        value.utf8
            .map { unreserved.contains($0) ? String(UnicodeScalar($0)) : String(format: "%%%02X", $0) }
            .joined()
    }

    private static let unreserved = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~".utf8)
}
