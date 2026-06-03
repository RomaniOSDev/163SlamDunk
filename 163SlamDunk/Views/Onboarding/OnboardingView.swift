//
//  OnboardingView.swift
//  163SlamDunk
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var page = 0

    private let pages: [OnboardingPageModel] = [
        OnboardingPageModel(
            symbol: "basketball.fill",
            title: "Log every shot",
            message: "Record makes and misses by court zone. Build a clear history you can review anytime."
        ),
        OnboardingPageModel(
            symbol: "person.3.sequence",
            title: "Players & practice",
            message: "Manage rosters, group workouts into sessions, and chase goals with challenges."
        ),
        OnboardingPageModel(
            symbol: "chart.line.uptrend.xyaxis",
            title: "See your trends",
            message: "Track accuracy, streaks, and totals. All data stays on this device—no sign-in required."
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button("Skip") {
                    finishOnboarding()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.slamAccent)
                .padding(.trailing, 20)
                .padding(.top, 8)
            }

            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, model in
                    OnboardingPageContent(model: model)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            bottomBar
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
        }
        .slamScreenChrome()
    }

    private var bottomBar: some View {
        HStack(spacing: 14) {
            if page > 0 {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        page -= 1
                    }
                } label: {
                    Text("Back")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous)
                                .stroke(Color.slamAccent.opacity(0.45), lineWidth: 2)
                        )
                        .foregroundColor(.slamAccent)
                }
                .buttonStyle(.plain)
            }

            if page < pages.count - 1 {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        page += 1
                    }
                } label: {
                    Text("Next")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous)
                                .fill(SlamDesign.primaryButtonFill)
                        )
                        .foregroundColor(.white)
                }
                .buttonStyle(.plain)
            } else {
                Button(action: finishOnboarding) {
                    Text("Get started")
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
    }

    private func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.28)) {
            hasCompletedOnboarding = true
        }
    }
}

private struct OnboardingPageModel {
    let symbol: String
    let title: String
    let message: String
}

private struct OnboardingPageContent: View {
    let model: OnboardingPageModel

    var body: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 24)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.slamAccent.opacity(0.35), Color.slamAccent.opacity(0.06), Color.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 120
                        )
                    )
                    .frame(width: 220, height: 220)

                Circle()
                    .fill(SlamDesign.cardFaceFill)
                    .frame(width: 132, height: 132)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.slamAccent.opacity(0.45), SlamDesign.orangeStroke],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: SlamDesign.shadowLifted.color, radius: 8, x: 0, y: 3)

                Image(systemName: model.symbol)
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.slamAccent, Color.slamAccent.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 12) {
                Text(model.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)

                Text(model.message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)

            Spacer(minLength: 24)
        }
        .padding(.horizontal, 8)
    }
}

#Preview {
    OnboardingView()
}
