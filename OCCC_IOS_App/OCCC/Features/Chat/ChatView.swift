import SwiftUI

struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var analytics: AnalyticsTracker
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            // Glassmorphic Background
            Color.occcOrange.opacity(0.05)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack(spacing: 16) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.title3.weight(.bold))
                            .foregroundColor(.occcGray)
                            .padding(8)
                            .background(Color.white.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(translationManager.t("Close chat"))
                    .accessibilityHint(translationManager.t("Double tap to dismiss the chat"))

                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.occcNavy)
                                .frame(width: 44, height: 44)

                            Image("sunny_icon")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                                .mask {
                                    Image("sunny_icon")
                                        .resizable()
                                        .scaledToFit()
                                        .luminanceToAlpha()
                                }
                                .blendMode(.screen)
                        }
                        .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 8) {
                                Text("Sunny")
                                    .font(.headline)

                                if appState.isDemoMode {
                                    Text(AppConfig.demoBadgeText)
                                        .font(.caption2.weight(.bold))
                                        .foregroundColor(.occcOrange)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.occcOrange.opacity(0.12))
                                        .cornerRadius(6)
                                }

                                if viewModel.isOnDeviceAI {
                                    HStack(spacing: 4) {
                                        Image(systemName: "apple.intelligence")
                                            .font(.caption2)
                                        Text(translationManager.t("On-Device AI"))
                                    }
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(.green)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.green.opacity(0.12))
                                    .cornerRadius(6)
                                }
                            }

                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color.green)
                                    .frame(width: 6, height: 6)
                                    .accessibilityHidden(true)
                                Text(translationManager.t("Online & Ready to Help"))
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(translationManager.t("Sunny, Online and ready to help"))

                    Spacer()
                }
                .padding()
                .background(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.05), radius: 5, y: 2)
                
                // Messages List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                            
                            if viewModel.isTyping {
                                HStack {
                                    TypingIndicator()
                                    Spacer()
                                }
                                .padding(.horizontal)
                                .id("typing")
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages) { _ in
                        if let lastId = viewModel.messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: viewModel.isTyping) { isTyping in
                        if isTyping {
                            withAnimation {
                                proxy.scrollTo("typing", anchor: .bottom)
                            }
                            // Announce to VoiceOver users that Sunny is typing
                            UIAccessibility.post(
                                notification: .announcement,
                                argument: translationManager.t("Sunny is typing a response")
                            )
                        }
                    }
                    .onChange(of: viewModel.messages) { messages in
                        // Announce new message from Sunny to VoiceOver users
                        if let lastMessage = messages.last, !lastMessage.isUser {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                UIAccessibility.post(
                                    notification: .announcement,
                                    argument: translationManager.t("Sunny said:") + " \(lastMessage.text)"
                                )
                            }
                        }
                    }
                }
                
                // Input Area
                VStack(spacing: 0) {
                    Divider()
                        .background(Color.occcOrange.opacity(0.2))
                    
                    HStack(spacing: 12) {
                        HStack {
                            TextField(translationManager.t("Ask Sunny anything..."), text: $viewModel.inputText)
                                .padding(12)
                                .font(.body)
                            
                            if !viewModel.inputText.isEmpty {
                                Button {
                                    viewModel.inputText = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary.opacity(0.6))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(translationManager.t("Clear message"))
                                .accessibilityHint(translationManager.t("Double tap to clear the message text"))
                                .padding(.trailing, 8)
                            }
                        }
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.occcOrange.opacity(0.1), lineWidth: 1)
                        )
                        .submitLabel(.send)
                        .onSubmit {
                            if !viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                analytics.track(event: .tap(name: "chat_send"))
                                viewModel.sendMessage()
                            }
                        }
                        
                        Button {
                            analytics.track(event: .tap(name: "chat_send"))
                            viewModel.sendMessage()
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray.opacity(0.3) : Color.occcOrange)
                                    .frame(width: 44, height: 44)

                                Image(systemName: "paperplane.fill")
                                    .font(.body.weight(.bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(translationManager.t("Send message"))
                        .accessibilityHint(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? translationManager.t("Enter a message first") : translationManager.t("Double tap to send your message to Sunny"))
                        .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial)
                }
            }
        }
        .onAppear {
            let greeting = translationManager.t("Hi there! I'm Sunny, your OCCC assistant.") + " ☀️\n\n" + translationManager.t("I can help you find your way around, locate food, or answer questions about events. How can I help you today?")
            viewModel.setInitialGreeting(greeting)
            analytics.track(event: .screenView(name: "chat"))
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    @EnvironmentObject var translationManager: TranslationManager
    @State private var cursorVisible = true

    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
                Text(message.text)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [Color.occcGray, Color.occcGray.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.white)
                    .font(.body)
                    .cornerRadius(20, corners: [.topLeft, .topRight, .bottomLeft])
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    .accessibilityLabel(translationManager.t("You said:") + " \(message.text)")
            } else {
                HStack(alignment: .bottom, spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.occcNavy)
                            .frame(width: 32, height: 32)

                        Image("sunny_icon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 30, height: 30)
                            .mask {
                                Image("sunny_icon")
                                    .resizable()
                                    .scaledToFit()
                                    .luminanceToAlpha()
                            }
                            .blendMode(.screen)
                    }
                    .accessibilityHidden(true)

                    HStack(spacing: 0) {
                        Text(message.text)

                        // Streaming cursor indicator
                        if message.isStreaming {
                            Text("▍")
                                .foregroundColor(.occcOrange)
                                .opacity(cursorVisible ? 1 : 0)
                                .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: cursorVisible)
                                .onAppear { cursorVisible.toggle() }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .foregroundColor(.primary)
                    .font(.body)
                    .cornerRadius(20, corners: [.topLeft, .topRight, .bottomRight])
                    .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(message.isStreaming ? translationManager.t("Sunny is responding") : translationManager.t("Sunny said:") + " \(message.text)")
                Spacer()
            }
        }
    }
}

struct TypingIndicator: View {
    @State private var showDot1 = false
    @State private var showDot2 = false
    @State private var showDot3 = false
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .opacity(showDot1 ? 1 : 0.3)
                .frame(width: 6, height: 6)
            Circle()
                .opacity(showDot2 ? 1 : 0.3)
                .frame(width: 6, height: 6)
            Circle()
                .opacity(showDot3 ? 1 : 0.3)
                .frame(width: 6, height: 6)
        }
        .foregroundColor(.secondary)
        .padding(12)
        .background(.ultraThinMaterial)
        .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
        .accessibilityLabel(translationManager.t("Sunny is typing"))
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever()) {
                showDot1 = true
            }
            withAnimation(.easeInOut(duration: 0.5).repeatForever().delay(0.2)) {
                showDot2 = true
            }
            withAnimation(.easeInOut(duration: 0.5).repeatForever().delay(0.4)) {
                showDot3 = true
            }
        }
    }
}

// Helper for rounded corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
