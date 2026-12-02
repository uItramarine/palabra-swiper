import SwiftUI

struct StartMenu: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var choice: Int
    @Binding var spanishFirst: Bool
    let sizes: [Int]
    let startRound: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("Скільки слів у раунді?").font(.headline)
                GeometryReader { geometry in
                    let width = geometry.size.width / CGFloat(sizes.count)
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.palabraPurple.opacity(0.08))
                        Capsule().fill(Color.palabraAccent)
                            .padding(4)
                            .frame(width: width)
                            .offset(x: CGFloat(choice) * width)
                        HStack(spacing: 0) {
                            ForEach(sizes.indices, id: \.self) { i in
                                Text(i == sizes.count - 1 ? "Всі" : String(sizes[i]))
                                    .font(.headline)
                                    .foregroundStyle(choice == i ? Color.white : Color.palabraPurple)
                                    .frame(width: width)
                            }
                        }
                    }
                    .contentShape(Capsule())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                choice = min(sizes.count - 1, max(0, Int(value.location.x / width)))
                            }
                    )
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
                .tint(Color.palabraAccent)
        }
        .padding(24)
        .background(Color.palabraSurface, in: RoundedRectangle(cornerRadius: 26))
    }
}
