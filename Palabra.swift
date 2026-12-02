// xcode: set sdk=iOS

import SwiftUI
import UIKit

@main
struct PalabraApp: App {
    var body: some Scene {
        WindowGroup { PracticeView().preferredColorScheme(.light) }
    }
}

private enum Phase { case menu, round, review, done }

private struct PracticeView: View {
    private let purple = Color(red: 0.39, green: 0.23, blue: 0.74)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var phase = Phase.menu
    @State private var choice = 0
    @State private var spanishFirst = true
    private let sizes = [10, 20, 40].filter { $0 <= words.count } + [words.count]
    @State private var roundWords: [Int] = []
    @State private var position = 0
    @State private var missed: [Int] = []
    @GestureState private var drag: CGFloat = 0
    @State private var exitOffset: CGFloat = 0
    @State private var moving = false

    private var count: Int { phase == .review ? missed.count : sizes[choice] }
    private var offset: CGFloat { moving ? exitOffset : drag }
    private var wordIndex: Int { phase == .review ? missed[position] : roundWords[position] }
    private var prompt: String { spanishFirst ? words[wordIndex].spanish : words[wordIndex].ukrainian }
    private var translation: String { spanishFirst ? words[wordIndex].ukrainian : words[wordIndex].spanish }
    private var title: String {
        switch phase {
        case .menu, .round, .review: return ""
        case .done: return "Раунд завершено"
        }
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        Text("P").italic().font(.title2.bold()).foregroundStyle(.white)
                            .frame(width: 34, height: 34).background(purple, in: RoundedRectangle(cornerRadius: 10))
                            .accessibilityHidden(true)
                        Text("Palabra").font(.title2.bold())
                        Spacer()
                    }
                    Divider()
                    if !title.isEmpty {
                        Text(title).font(.largeTitle.bold()).multilineTextAlignment(.center)
                    }
                    if phase == .menu {
                        startMenu
                    } else {
                        if phase != .done {
                            VStack {
                                HStack {
                                    Text(phase == .round ? "Раунд" : "Повторення")
                                    Spacer()
                                    Text("\(position + 1) / \(count)").monospacedDigit()
                                }.font(.subheadline.weight(.semibold))
                                ProgressView(value: Double(position + 1), total: Double(count)).tint(purple)
                            }
                        }
                        ZStack {
                            RoundedRectangle(cornerRadius: 26).fill(purple.opacity(0.13))
                                .padding(.horizontal, 8).offset(y: 8)
                            VStack(spacing: 14) {
                                Text(phase == .done ? "Знайомі слова" : "Clase \(words[wordIndex].lesson)")
                                    .font(.subheadline.weight(.semibold)).foregroundStyle(purple)
                                    .padding(.horizontal, 14).padding(.vertical, 6)
                                    .background(purple.opacity(0.09), in: Capsule())
                                Spacer(minLength: 10)
                                Text(phase == .done ? "\(sizes[choice] - missed.count) / \(sizes[choice])" : prompt)
                                    .font(.system(size: 48, weight: .semibold, design: .serif))
                                    .lineLimit(2).minimumScaleFactor(0.55).multilineTextAlignment(.center)
                                if phase == .review {
                                    Text(translation).font(.title3).multilineTextAlignment(.center)
                                    Text(words[wordIndex].pronunciation)
                                        .font(.body).foregroundStyle(purple)
                                        .accessibilityLabel("Вимова: \(words[wordIndex].pronunciation)")
                                }
                                if phase == .done { Text("Незнайомих слів — \(missed.count)") }
                                Spacer(minLength: 10)
                            }
                            .padding(22).frame(maxWidth: .infinity)
                            .background(.white, in: RoundedRectangle(cornerRadius: 26))
                            .shadow(color: purple.opacity(0.1), radius: 12, y: 6)
                            .rotationEffect(.degrees(reduceMotion ? 0 : Double(offset / 23)))
                            .offset(x: reduceMotion ? 0 : offset)
                            .opacity(moving && exitOffset != 0 ? 0 : 1)
                            .accessibilityElement(children: .combine)
                            .gesture(DragGesture(minimumDistance: 12)
                                .updating($drag) { value, state, transaction in
                                    guard phase != .done, !moving else { return }
                                    transaction.animation = nil
                                    state = value.translation.width
                                }
                                .onEnded { value in
                                    let x = value.translation.width
                                    if abs(x) > abs(value.translation.height),
                                       abs(x) > 54 || (abs(x) > 22 && abs(value.predictedEndTranslation.width) > 120) {
                                        advance(x > 0 ? 1 : -1, width: geo.size.width, from: x)
                                    }
                                })
                        }
                        .animation(.interactiveSpring(response: 0.32, dampingFraction: 0.78), value: drag)
                        .frame(height: max(215, min(geo.size.height * 0.38, 345)))
                        if phase == .done {
                            action("Новий раунд", color: purple) {
                                startRound()
                            }
                            action("На головну", color: .secondary) {
                                phase = .menu
                            }
                        } else {
                            HStack(spacing: 12) {
                                action(phase == .round ? "Не знаю" : "Попереднє", color: phase == .round ? .pink : purple) {
                                    advance(-1, width: geo.size.width)
                                }.disabled(phase == .review && position == 0)
                                action(phase == .round ? "Знаю" : position + 1 == count ? "Завершити" : "Наступне", color: phase == .round ? .teal : purple) {
                                    advance(1, width: geo.size.width)
                                }
                            }.disabled(moving)
                        }
                    }
                }.padding(22).frame(maxWidth: 510).frame(maxWidth: .infinity)
            }.background(LinearGradient(colors: [Color(red: 0.93, green: 0.89, blue: 0.99), Color(red: 0.98, green: 0.97, blue: 0.99)], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        }
    }

    private var startMenu: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("Скільки слів у раунді?").font(.headline)
                GeometryReader { geometry in
                    let width = geometry.size.width / CGFloat(sizes.count)
                    ZStack(alignment: .leading) {
                        Capsule().fill(purple.opacity(0.08))
                        Capsule().fill(purple)
                            .padding(4)
                            .frame(width: width)
                            .offset(x: CGFloat(choice) * width)
                        HStack(spacing: 0) {
                            ForEach(sizes.indices, id: \.self) { i in
                                Text(i == sizes.count - 1 ? "Всі" : String(sizes[i]))
                                    .font(.headline)
                                    .foregroundStyle(choice == i ? Color.white : purple)
                                    .frame(width: width)
                            }
                        }
                    }
                    .contentShape(Capsule())
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            choice = min(sizes.count - 1, max(0, Int(value.location.x / width)))
                        })
                    .animation(reduceMotion ? nil : .spring(response: 0.26, dampingFraction: 0.85), value: choice)
                }
                .frame(height: 54)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Кількість слів")
                .accessibilityValue(choice == sizes.count - 1 ? "Всі, \(words.count)" : String(sizes[choice]))
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: choice = min(choice + 1, sizes.count - 1)
                    case .decrement: choice = max(choice - 1, 0)
                    @unknown default: break
                    }
                }
            }
            VStack(spacing: 8) {
                Text("Якою мовою починати?").font(.headline)
                Picker("Мова першого слова", selection: $spanishFirst) {
                    Text("ES").tag(true)
                    Text("UA").tag(false)
                }
                .pickerStyle(.segmented)
            }
            Button("Почати", action: startRound)
                .font(.headline)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(purple)
        }
        .padding(24)
        .background(.white, in: RoundedRectangle(cornerRadius: 26))
    }

    private func startRound() {
        roundWords = Array(words.indices.shuffled().prefix(sizes[choice]))
        missed.removeAll()
        position = 0
        phase = .round
    }

    private func action(_ label: String, color: Color, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Text(label).font(.headline).frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(color).background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func advance(_ direction: Int, width: CGFloat, from origin: CGFloat = 0) {
        guard !moving, phase != .done, !(phase == .review && position == 0 && direction < 0) else { return }
        moving = true
        exitOffset = origin
        UISelectionFeedbackGenerator().selectionChanged()
        Task { @MainActor in
            await Task.yield()
            withAnimation(.easeOut(duration: reduceMotion ? 0.09 : 0.19)) {
                exitOffset = CGFloat(direction) * width * 1.15
            }
            try? await Task.sleep(nanoseconds: reduceMotion ? 90_000_000 : 190_000_000)
            let last = position + 1 == count
            if phase == .round && direction < 0 { missed.append(wordIndex) }
            if last && (phase == .round || direction > 0) {
                phase = phase == .round && !missed.isEmpty ? .review : .done
                position = 0
            } else {
                position += phase == .round ? 1 : direction
            }
            exitOffset = reduceMotion ? 0 : CGFloat(-direction) * 28
            withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                exitOffset = 0
                moving = false
            }
            if voiceOver {
                let message = phase == .done ? title : prompt + (phase == .review ? ", " + translation + ", вимова: " + words[wordIndex].pronunciation : "")
                UIAccessibility.post(notification: .announcement, argument: message)
            }
        }
    }
}
