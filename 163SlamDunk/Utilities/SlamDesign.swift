//
//  SlamDesign.swift
//  163SlamDunk
//

import SwiftUI

// MARK: - Tokens (static — без пересчёта на кадр)

enum SlamDesign {
    static let cornerXL: CGFloat = 22
    static let cornerLarge: CGFloat = 18
    static let cornerMedium: CGFloat = 14
    static let cornerSmall: CGFloat = 10

    /// Тонкая оранжевая кайма (один stroke, дешево для GPU)
    static let orangeStroke = Color.slamAccent.opacity(0.2)

    /// Фон экрана: 2 стопа, один прямоугольник на весь экран
    static var screenFill: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1, green: 1, blue: 1),
                Color(red: 0.96, green: 0.965, blue: 0.985)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// Карточка: свет сверху — объём без второго shadow
    static var cardFaceFill: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1, green: 1, blue: 1),
                Color(red: 0.98, green: 0.985, blue: 0.995),
                Color(red: 0.94, green: 0.95, blue: 0.97)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var insetFaceFill: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1, green: 1, blue: 1),
                Color(red: 0.97, green: 0.975, blue: 0.99)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var primaryButtonFill: LinearGradient {
        LinearGradient(
            colors: [
                Color.slamAccent,
                Color(red: 0.92, green: 0.22, blue: 0.02)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let shadowFloating = (color: Color.black.opacity(0.07), radius: CGFloat(10), y: CGFloat(4))
    static let shadowLifted = (color: Color.black.opacity(0.05), radius: CGFloat(5), y: CGFloat(2))

    /// Совместимость с hero / кастомными блоками (одна тень)
    static var shadowColor: Color { shadowFloating.color }
}

/// Уровень тени: один `shadow` на карточку, без blur-модификаторов на скролл.
enum SlamCardStyle: Hashable {
    /// Списки, горизонтальные полосы — мягкая тень
    case lifted
    /// Крупные блоки, графики, empty state
    case floating
    /// Только градиент + обводка (плотные сетки, вложенные плитки)
    case flat
}

// MARK: - Section chrome

struct SlamSectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.primary)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.slamAccent)
            }
        }
        .padding(.horizontal, 4)
    }
}

struct SlamEmptyState: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 44, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.slamAccent.opacity(0.88), Color.slamAccent.opacity(0.42)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(title)
                .font(.headline)
                .foregroundColor(.black)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .slamCard(cornerRadius: SlamDesign.cornerLarge, style: .floating)
        .padding(.horizontal, 4)
    }
}

// MARK: - Surface modifiers (один shadow + один fill + один stroke)

extension View {
    /// Карточка: градиентное «тело», одна тень по стилю, тонкая кайма.
    func slamCard(cornerRadius: CGFloat = SlamDesign.cornerLarge, style: SlamCardStyle = .floating) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background {
            Group {
                switch style {
                case .flat:
                    shape.fill(SlamDesign.cardFaceFill)
                case .lifted:
                    shape.fill(SlamDesign.cardFaceFill)
                        .shadow(
                            color: SlamDesign.shadowLifted.color,
                            radius: SlamDesign.shadowLifted.radius,
                            x: 0,
                            y: SlamDesign.shadowLifted.y
                        )
                case .floating:
                    shape.fill(SlamDesign.cardFaceFill)
                        .shadow(
                            color: SlamDesign.shadowFloating.color,
                            radius: SlamDesign.shadowFloating.radius,
                            x: 0,
                            y: SlamDesign.shadowFloating.y
                        )
                }
            }
        }
        .overlay {
            shape.stroke(
                LinearGradient(
                    colors: [SlamDesign.orangeStroke.opacity(0.9), Color.black.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
        }
    }

    /// Обратная совместимость: «парящая» карточка.
    func slamElevatedCard(cornerRadius: CGFloat = SlamDesign.cornerLarge) -> some View {
        slamCard(cornerRadius: cornerRadius, style: .floating)
    }

    /// Для ячеек в `List` / длинных списков — лёгкая тень.
    func slamLiftedCard(cornerRadius: CGFloat = SlamDesign.cornerLarge) -> some View {
        slamCard(cornerRadius: cornerRadius, style: .lifted)
    }

    /// Вложенные плитки: градиент + кайма, без тени.
    func slamFlatCard(cornerRadius: CGFloat = SlamDesign.cornerMedium) -> some View {
        slamCard(cornerRadius: cornerRadius, style: .flat)
    }

    /// Вложенные плитки (алиас): мягкий градиент без тени.
    func slamInsetCard(cornerRadius: CGFloat = SlamDesign.cornerMedium) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background {
            shape.fill(SlamDesign.insetFaceFill)
        }
        .overlay {
            shape.stroke(Color.black.opacity(0.07), lineWidth: 1)
        }
    }

    /// Фон экрана: один градиент на весь `ScrollView` / контейнер.
    func slamScreenChrome() -> some View {
        background {
            Rectangle()
                .fill(SlamDesign.screenFill)
                .ignoresSafeArea()
        }
    }
}

// MARK: - Buttons

struct SlamPrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous)
                        .fill(SlamDesign.primaryButtonFill)
                        .shadow(color: Color.slamAccent.opacity(0.28), radius: 6, x: 0, y: 3)
                )
                .foregroundColor(.white)
        }
        .buttonStyle(.plain)
    }
}

struct SlamSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.slamAccent, Color.slamAccent.opacity(0.75)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
                .foregroundColor(.slamAccent)
        }
        .buttonStyle(.plain)
    }
}

struct SlamChip: View {
    let text: String
    var prominent: Bool = false

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background {
                Group {
                    if prominent {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.slamAccent.opacity(0.18), Color.slamAccent.opacity(0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    } else {
                        Capsule().fill(Color.black.opacity(0.055))
                    }
                }
            }
            .foregroundColor(prominent ? .slamAccent : .secondary)
    }
}
