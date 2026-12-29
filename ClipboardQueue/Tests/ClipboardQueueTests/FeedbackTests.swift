import Foundation
import Testing

@testable import ClipboardQueue

struct FeedbackTests {
    private let info: [String: Any] = ["CFBundleShortVersionString": "1.0", "CFBundleVersion": "abc1234-dirty"]

    @Test func encodesEveryFieldSoTheFormReadsItBack() throws {
        let feedback = Feedback(message: "a+b & c=d ✓\nline 2", email: "a+b@example.com", info: info)

        let body = try #require(feedback.request.httpBody)

        #expect(
            String(decoding: body, as: UTF8.self)
                == "entry.1110684748=Clipboard%20Queue&entry.453646121=1.0&entry.728029446=abc1234-dirty"
                + "&entry.1447915239=a%2Bb%20%26%20c%3Dd%20%E2%9C%93%0Aline%202&entry.1551617301=a%2Bb%40example.com")
    }

    @Test func postsToTheFormResponseEndpoint() {
        let request = Feedback(message: "Hi", email: "", info: info).request

        #expect(request.httpMethod == "POST")
        #expect(request.url?.lastPathComponent == "formResponse")
    }

    @Test(arguments: ["", " \n\t"])
    func aMessageWithNoTextIsBlank(message: String) {
        #expect(Feedback(message: message, email: "a@example.com", info: info).isBlank)
    }

    @Test func aMessageWithTextIsNotBlank() {
        #expect(!Feedback(message: " Hi ", email: "", info: info).isBlank)
    }

    @Test func anAcceptedSendSucceeds() async throws {
        try await Feedback(message: "Hi", email: "", info: info).send(using: session(answering: Accepts.self))
    }

    @Test func aRefusedSendFailsWithTheStatus() async {
        await #expect(throws: Feedback.Refused(status: 400)) {
            try await Feedback(message: "Hi", email: "", info: info).send(using: session(answering: Refuses.self))
        }
    }

    @Test func aRefusalNamesTheStatus() {
        #expect(Feedback.Refused(status: 400).localizedDescription == "Google Forms answered with status 400.")
    }

    @Test func aSendWithNoConnectionFailsWithTheCause() async {
        await #expect(throws: URLError.self) {
            try await Feedback(message: "Hi", email: "", info: info).send(using: session(answering: Offline.self))
        }
    }

    private func session(answering stub: AnswerStub.Type) -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [stub]
        return URLSession(configuration: configuration)
    }
}

/// Answers every request without touching the network.
private class AnswerStub: URLProtocol {
    /// `nil` means there is no connection.
    class var status: Int? { nil }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        guard let status = Self.status, let url = request.url,
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)
        else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocolDidFinishLoading(self)
    }
}

private final class Accepts: AnswerStub {
    override class var status: Int? { 200 }
}

private final class Refuses: AnswerStub {
    override class var status: Int? { 400 }
}

private final class Offline: AnswerStub {}
