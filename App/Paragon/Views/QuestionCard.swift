import SwiftUI
import ParagonCore

/// PARAGON's one look for a small box that asks him a question (build 405, "same look for
/// question boxes", first offered at build 347): a card on a dimmed page, a full-colour main
/// button and a quiet second one. "What is next?" came first; the Steward questions, the
/// "Delete…?" questions and the like now wear the same card instead of Apple's floating
/// `confirmationDialog`.
///
/// This is the frame only: the dimmed page (a tap on it, and Escape on the Mac, answer with the
/// quiet button) and the card. What goes inside is the caller's.
struct QuestionCardShell<Content: View>: View {
    let cardID: String
    /// A tap on the dimmed page: always the quiet answer (Cancel, Not now, Only here).
    let dismiss: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Color.black.opacity(dim)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: dismiss)
                .accessibilityHidden(true)
            VStack(spacing: 0) { content }
                .padding(16)
                .frame(maxWidth: 340)
                .background(Color(PlatformColor.systemBackgroundColour), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5))
                .padding(.horizontal, 24)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier(cardID)
        }
    }

    private var dim: Double {
        #if os(macOS)
        0.25
        #else
        0.35
        #endif
    }
}

/// The quiet second answer under a card's main button: plain words, Escape on the Mac.
struct QuestionQuietButton: View {
    let title: String
    let id: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .buttonStyle(.plain)
            .font(Txt.value)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .fixedSize()
            .padding(.top, 12)
            .padding(.bottom, 2)
            .keyboardShortcut(.cancelAction)
            .accessibilityIdentifier(id)
    }
}

/// A question with one main answer and a quiet second one: a title, optional small words, the
/// main button in full colour (Return on the Mac) and **Cancel** (Escape).
struct QuestionCard: View {
    let title: String
    var message: String?
    var tint: Color
    let mainTitle: String
    var secondTitle = "Cancel"
    var cardID = "question.card"
    var mainID = "question.main"
    var secondID = "question.second"
    let mainAction: () -> Void
    let secondAction: () -> Void

    var body: some View {
        QuestionCardShell(cardID: cardID, dismiss: secondAction) {
            Text(title)
                .font(Txt.sectionTitle)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let message {
                Text(message)
                    .font(Txt.value)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 3)
            }
            Button(action: mainAction) {
                Text(mainTitle).lineLimit(1).minimumScaleFactor(0.8)
            }
            .buttonStyle(MainButtonStyle(color: tint))
            .keyboardShortcut(.defaultAction)
            .padding(.top, 14)
            .accessibilityIdentifier(mainID)
            QuestionQuietButton(title: secondTitle, id: secondID, action: secondAction)
        }
    }
}

extension View {
    /// The card's place of a `confirmationDialog` with one main answer: the same words, the
    /// same two answers. **The main answer runs first, then the box closes**, so a caller that
    /// reads an item it is presenting still has it. A destructive question gets a red main
    /// button (full colour, never grey).
    func questionCard(isPresented: Binding<Bool>, title: String, message: String? = nil,
                      mainTitle: String, destructive: Bool = false, tint: Color = ParaKind.project.tint,
                      secondTitle: String = "Cancel", cardID: String = "question.card",
                      mainID: String = "question.main", secondID: String = "question.second",
                      main: @escaping () -> Void, second: @escaping () -> Void = {}) -> some View {
        overlay {
            if isPresented.wrappedValue {
                QuestionCard(title: title, message: message, tint: destructive ? Color.red : tint,
                             mainTitle: mainTitle, secondTitle: secondTitle,
                             cardID: cardID, mainID: mainID, secondID: secondID,
                             mainAction: { main(); isPresented.wrappedValue = false },
                             secondAction: { second(); isPresented.wrappedValue = false })
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .animation(Motion.arrive, value: isPresented.wrappedValue)
    }
}
