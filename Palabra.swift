import SwiftUI
import UIKit

@main
struct PalabraApp: App {
    var body: some Scene {
        WindowGroup { ThemeRoot() }
    }
}

private struct ThemeRoot: View {
    @AppStorage("appearance") private var appearance = Appearance.system

    var body: some View {
        PracticeView(appearance: $appearance)
            .preferredColorScheme(appearance.colorScheme)
    }
}

private enum Appearance: String, CaseIterable {
    case system, light, dark

    var title: String {
        switch self {
        case .system: return "Як у системі"
        case .light: return "Світла"
        case .dark: return "Темна"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

extension Color {
    static let palabraAccent = Color(red: 0.39, green: 0.23, blue: 0.74)
    static let palabraPurple = Color(
        uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(red: 0.79, green: 0.68, blue: 1, alpha: 1)
            }
            return UIColor(red: 0.39, green: 0.23, blue: 0.74, alpha: 1)
        })
    static let palabraSurface = Color(
        uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(red: 0.17, green: 0.14, blue: 0.22, alpha: 1)
            }
            return .white
        })
}

private struct PracticeView: View {
    @Binding var appearance: Appearance
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var round = PracticeRound()
    @State private var choice = 0
    @State private var plural = false
    private enum Hint { case plural, stress }
    @GestureState private var hint: Hint?
    @State private var spanishFirst = true
    @GestureState private var drag: CGFloat = 0
    @State private var exitOffset: CGFloat = 0
    @State private var moving = false
    @State private var showingSettings = false

    private let sizes = [10, 20, 40].filter { $0 <= words.count } + [words.count]
    private let purple = Color.palabraPurple
    private var offset: CGFloat { moving ? exitOffset : drag }
    private var backgroundColors: [Color] {
        if colorScheme == .dark {
            return [Color(red: 0.14, green: 0.10, blue: 0.20), Color(red: 0.08, green: 0.07, blue: 0.11)]
        }
        return [Color(red: 0.93, green: 0.89, blue: 0.99), Color(red: 0.98, green: 0.97, blue: 0.99)]
    }

    var body: some View {
        if showingSettings {
            NavigationStack {
                Form {
                    Picker("Тема", selection: $appearance) {
                        ForEach(Appearance.allCases, id: \.self) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.inline)
                }
                .navigationTitle("Налаштування")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Готово") { showingSettings = false }
                    }
                }
            }
            .tint(purple)
        } else {
            practice
        }
    }

    private var practice: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 20) {
                    header
                    Divider()
                    if round.phase == .menu {
                        StartMenu(choice: $choice, spanishFirst: $spanishFirst, sizes: sizes, startRound: startRound)
                    } else {
                        if round.phase == .done {
                            Text("Раунд завершено").font(.largeTitle.bold()).multilineTextAlignment(.center)
                        } else {
                            progress
                        }
                        card(width: geo.size.width)
                            .frame(height: max(215, min(geo.size.height * 0.38, 345)))
                        if round.phase == .review, round.current?.plural != nil {
                            Toggle("Множина", isOn: $plural)
                                .font(.subheadline)
                                .fixedSize()
                                .tint(purple)
                        }
                        if let hint, let text = explanation(for: hint) { hintBubble(text) }
                        if round.phase != .review { controls(width: geo.size.width) }
                    }
                }
                .padding(22)
                .frame(maxWidth: 510)
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if round.phase == .review {
                    controls(width: geo.size.width)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 8)
                        .frame(maxWidth: 510)
                        .frame(maxWidth: .infinity)
                        .background(.regularMaterial)
                }
            }
            .background(
                LinearGradient(
                    colors: backgroundColors,
                    startPoint: .top, endPoint: .bottom
                ).ignoresSafeArea())
        }

    }

    private var header: some View {
        HStack {
            Text("P").italic().font(.title2.bold()).foregroundStyle(.white)
                .frame(width: 34, height: 34).background(Color.palabraAccent, in: RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
            Text("Palabra").font(.title2.bold())
            Spacer()
            if round.phase == .menu {
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                }
                .tint(purple)
                .accessibilityLabel("Налаштування")
            }
        }
    }

    private var progress: some View {
        VStack {
            HStack {
                Text(round.phase == .review ? "Повторення" : "Раунд")
                Spacer()
                Text("\(round.position + 1) / \(round.count)").monospacedDigit()
            }.font(.subheadline.weight(.semibold))
            ProgressView(value: Double(round.position + 1), total: Double(round.count)).tint(purple)
        }
    }

    private var currentForm: WordForm? {
        guard let word = round.current else { return nil }
        if plural, round.phase == .review, let form = word.plural { return form }
        return word.singular
    }

    private func prompt(_ word: WordForm) -> String {
        spanishFirst ? word.spanish : word.ukrainian
    }

    private func translation(_ word: WordForm) -> String {
        spanishFirst ? word.ukrainian : word.spanish
    }

    private var announcement: String {
        guard let word = currentForm else { return "Раунд завершено" }
        if round.phase == .review {
            return "\(prompt(word)), \(translation(word)), вимова: \(word.pronunciation)"
        }
        return prompt(word)
    }

    @ViewBuilder
    private var pluralHelp: some View {
        if plural, round.phase == .review {
            hintButton(.plural, label: "Як утворюється ця множина?")
        }
    }

    private func explanation(for hint: Hint) -> String? {
        guard round.phase == .review, let word = round.current, let form = currentForm else { return nil }
        switch hint {
        case .plural: return plural ? pluralExplanation(for: word) : nil
        case .stress: return stressExplanation(for: form) + "\n" + form.pronunciation
        }
    }

    private func hintButton(_ kind: Hint, label: String) -> some View {
        Image(systemName: hint == kind ? "questionmark.circle.fill" : "questionmark.circle")
            .font(.body)
            .foregroundStyle(purple)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($hint) { _, active, _ in active = kind }
            )
            .accessibilityLabel(label)
            .accessibilityValue(explanation(for: kind) ?? "")
    }

    private func hintBubble(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: 350)
            .background(Color.palabraPurple.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
            .allowsHitTesting(false)
    }

    private func card(width: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26).fill(purple.opacity(0.13))
                .padding(.horizontal, 8).offset(y: 8)
            VStack(spacing: 14) {
                Text(round.current.map { "Clase \($0.lesson)" } ?? "Знайомі слова")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(purple)
                    .padding(.horizontal, 14).padding(.vertical, 6)
                    .background(purple.opacity(0.09), in: Capsule())
                Spacer(minLength: 10)
                HStack(spacing: 0) {
                    Text(currentForm.map(prompt) ?? "\(round.knownCount) / \(round.total)")
                        .font(.system(size: 48, weight: .semibold, design: .serif))
                        .lineLimit(2).minimumScaleFactor(0.55).multilineTextAlignment(.center)
                    if spanishFirst { pluralHelp }
                }
                if round.phase == .review, let word = currentForm {
                    HStack(spacing: 0) {
                        Text(translation(word)).font(.title3).multilineTextAlignment(.center)
                        if !spanishFirst { pluralHelp }
                    }
                    HStack(spacing: 0) {
                        Text(word.pronunciation)
                            .font(.body).foregroundStyle(purple)
                            .accessibilityLabel("Вимова: \(word.pronunciation)")
                        hintButton(.stress, label: "Чому тут такий наголос?")
                    }
                }
                if round.phase == .done { Text("Незнайомих слів — \(round.missedCount)") }
                Spacer(minLength: 10)
            }
            .padding(22).frame(maxWidth: .infinity)
            .background(Color.palabraSurface, in: RoundedRectangle(cornerRadius: 26))
            .shadow(color: purple.opacity(0.1), radius: 12, y: 6)
            .rotationEffect(.degrees(reduceMotion ? 0 : Double(offset / 23)))
            .offset(x: reduceMotion ? 0 : offset)
            .opacity(moving && exitOffset != 0 ? 0 : 1)
            .accessibilityElement(children: round.phase == .review ? .contain : .combine)
            .simultaneousGesture(
                DragGesture(minimumDistance: 12)
                    .updating($drag) { value, state, transaction in
                        guard round.phase != .done, !moving else { return }
                        transaction.animation = nil
                        state = value.translation.width
                    }
                    .onEnded { value in
                        let x = value.translation.width
                        if abs(x) > abs(value.translation.height),
                            abs(x) > 54 || (abs(x) > 22 && abs(value.predictedEndTranslation.width) > 120)
                        {
                            advance(x > 0 ? .right : .left, width: width, from: x)
                        }
                    })
        }
        .animation(.interactiveSpring(response: 0.32, dampingFraction: 0.78), value: drag)
    }

    @ViewBuilder
    private func controls(width: CGFloat) -> some View {
        if round.phase == .done {
            if round.missedCount > 0 {
                Button {
                    round.repeatMissed()
                } label: {
                    Text("Повторити")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 54)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.palabraAccent)
                .accessibilityHint("Ще раз перевірити незнайомі слова")
            }
            action("Новий раунд", color: purple, perform: startRound)
            action("На головну", color: .secondary) { round = PracticeRound() }
        } else {
            let reviewing = round.phase == .review
            let nextLabel = round.isLast ? "Завершити" : "Наступне"
            HStack(spacing: 12) {
                action(reviewing ? "Попереднє" : "Не знаю", color: reviewing ? purple : .pink) {
                    advance(.left, width: width)
                }.disabled(!round.canSwipe(.left))
                action(reviewing ? nextLabel : "Знаю", color: reviewing ? purple : .teal) {
                    advance(.right, width: width)
                }
            }.disabled(moving)
        }
    }

    private func startRound() {
        round.start(size: sizes[choice])
    }

    private func action(_ label: String, color: Color, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Text(label).font(.headline).frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(color).background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func advance(_ direction: Swipe, width: CGFloat, from origin: CGFloat = 0) {
        guard !moving, round.canSwipe(direction) else { return }
        let sign: CGFloat = direction == .right ? 1 : -1
        moving = true
        exitOffset = origin
        UISelectionFeedbackGenerator().selectionChanged()
        Task { @MainActor in
            await Task.yield()
            withAnimation(.easeOut(duration: reduceMotion ? 0.09 : 0.19)) {
                exitOffset = sign * width * 1.15
            }
            try? await Task.sleep(nanoseconds: reduceMotion ? 90_000_000 : 190_000_000)
            plural = false
            round.swipe(direction)
            exitOffset = reduceMotion ? 0 : -sign * 28
            withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                exitOffset = 0
                moving = false
            }
            if voiceOver {
                UIAccessibility.post(notification: .announcement, argument: announcement)
            }
        }
    }
}
