import SwiftUI

/// The Send Feedback window. The design has no frame for it, so it uses standard controls.
struct FeedbackView: View {
    let onClose: () -> Void

    @State private var message = ""
    @State private var email = ""
    @State private var status = Status.editing

    private enum Status: Equatable {
        case editing
        case sending
        case sent
        case failed(String)
    }

    private var feedback: Feedback {
        Feedback(message: message, email: email, info: Bundle.main.infoDictionary ?? [:])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's working, what isn't, and what would you like to see?")
                .font(Theme.ui(13))
                .foregroundStyle(Theme.ink)

            Group {
                TextEditor(text: $message)
                    .font(Theme.ui(13))
                    .frame(height: 140)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(Theme.controlBorder, lineWidth: 1)
                    )
                    .accessibilityLabel("Message")
                TextField("Email, if you'd like a reply (optional)", text: $email)
                    .textFieldStyle(.roundedBorder)
            }
            .disabled(status == .sending)

            Text("Your message, your email and the app's version go to a Google Form.")
                .font(Theme.ui(11))
                .foregroundStyle(Theme.label)

            HStack(spacing: 8) {
                statusText
                Spacer()
                Button("Close", action: onClose).keyboardShortcut(.cancelAction)
                Button("Send") { Task { await send() } }
                    .keyboardShortcut(.defaultAction)
                    .disabled(feedback.isBlank || status == .sending)
            }
        }
        .padding(20)
        .frame(width: 420)
        .background(Theme.paneBG)
    }

    @ViewBuilder private var statusText: some View {
        switch status {
        case .editing: EmptyView()
        case .sending: Text("Sending…").font(Theme.ui(12)).foregroundStyle(Theme.label)
        case .sent:
            // Gone once the next message is started, so it can't seem to be about that one.
            if feedback.isBlank {
                Text("Thanks, your feedback was sent.").font(Theme.ui(12)).foregroundStyle(Theme.label)
            }
        case .failed(let reason):
            Text("Couldn't send your feedback. \(reason)")
                .font(Theme.ui(12, .semibold))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func send() async {
        status = .sending
        do {
            try await feedback.send()
            message = ""
            email = ""
            status = .sent
        } catch {
            status = .failed(error.localizedDescription)
        }
    }
}
