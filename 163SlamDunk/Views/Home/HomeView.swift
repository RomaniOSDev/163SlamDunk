//
//  HomeView.swift
//  163SlamDunk
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @Binding var selectedTab: Int

    private let widgetColumns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Hey there"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroSection
                    iconRibbon
                    LazyVGrid(columns: widgetColumns, spacing: 12) {
                        HomeTodayWidget(
                            makes: viewModel.makesTodayCount,
                            misses: viewModel.missesTodayCount,
                            total: viewModel.shotsLoggedToday
                        )
                        HomeOverviewWidget(
                            fg: viewModel.overallPercentage,
                            streak: viewModel.globalBestStreak,
                            points: viewModel.totalPoints
                        )
                    }
                    challengeSpotlight
                    if let session = viewModel.latestSession {
                        HomeLastSessionWidget(session: session) {
                            selectedTab = HomeTab.practice.rawValue
                        }
                    } else {
                        HomePlaceholderSessionCard {
                            selectedTab = HomeTab.practice.rawValue
                        }
                    }
                    if let record = viewModel.spotlightRecord {
                        HomeRecordWidget(record: record) {
                            selectedTab = HomeTab.player.rawValue
                        }
                    }
                    HomeActivityWidget(shots: viewModel.recentShotsGlobally) {
                        selectedTab = HomeTab.player.rawValue
                    }
                    HomeShortcutsSection(selectedTab: $selectedTab)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await MainActor.run { viewModel.loadFromUserDefaults() }
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }

    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            Image("HomeHero")
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [.black.opacity(0.55), .black.opacity(0.15), .clear],
                        startPoint: .bottom,
                        endPoint: .center
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: SlamDesign.cornerXL, style: .continuous))
            VStack(alignment: .leading, spacing: 6) {
                Text(greeting)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Your shooting hub — stats, practice, and goals in one place.")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    heroPill(icon: "person.fill", text: viewModel.selectedPlayer?.name ?? "Pick a player")
                    heroPill(icon: "flame.fill", text: "\(viewModel.practicesTodayCount) practice(s) today")
                }
                .padding(.top, 4)
            }
            .padding(18)
        }
        .shadow(color: SlamDesign.shadowFloating.color, radius: SlamDesign.shadowFloating.radius, x: 0, y: SlamDesign.shadowFloating.y)
    }

    private func heroPill(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
            Text(text)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var iconRibbon: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(HomeRibbonIcon.allCases) { item in
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.slamAccent.opacity(0.28), Color.slamAccent.opacity(0.08)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 58, height: 58)
                            Image(systemName: item.symbol)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.slamAccent, .slamAccent.opacity(0.7)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }
                        Text(item.title)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    .frame(width: 72)
                }
                Image("HomeHoop")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(SlamDesign.orangeStroke, lineWidth: 1)
                    )
            }
            .padding(.vertical, 4)
        }
    }

    private var challengeSpotlight: some View {
        Group {
            if let ch = viewModel.primaryActiveChallenge {
                HomeChallengeSpotlightCard(challenge: ch) {
                    selectedTab = HomeTab.challenges.rawValue
                }
            } else {
                HomeNoChallengeCard {
                    selectedTab = HomeTab.challenges.rawValue
                }
            }
        }
    }
}

// MARK: - Tab routing

private enum HomeTab: Int {
    case home = 0
    case player = 1
    case players = 2
    case practice = 3
    case challenges = 4
    case stats = 5
    case settings = 6
}

// MARK: - Ribbon

private enum HomeRibbonIcon: String, CaseIterable, Identifiable {
    case hoop = "sportscourt"
    case shot = "figure.basketball"
    case chart = "chart.line.uptrend.xyaxis"
    case trophy = "trophy.fill"
    case timer = "timer"
    case target = "scope"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .hoop: return "sportscourt.fill"
        case .shot: return "figure.basketball"
        case .chart: return "chart.line.uptrend.xyaxis"
        case .trophy: return "trophy.fill"
        case .timer: return "timer"
        case .target: return "scope"
        }
    }

    var title: String {
        switch self {
        case .hoop: return "Court"
        case .shot: return "Shots"
        case .chart: return "Trend"
        case .trophy: return "Wins"
        case .timer: return "Clock"
        case .target: return "Aim"
        }
    }
}

// MARK: - Widgets

private struct HomeTodayWidget: View {
    let makes: Int
    let misses: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Today", systemImage: "sun.max.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.slamAccent)
                Spacer()
                Image(systemName: "basketball.fill")
                    .font(.title3)
                    .foregroundColor(.slamAccent.opacity(0.85))
            }
            Text("\(total)")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundColor(.primary)
            Text("attempts logged")
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(spacing: 8) {
                HomeMiniStatChip(icon: "checkmark.circle.fill", value: "\(makes)", label: "Made", tint: .slamAccent)
                HomeMiniStatChip(icon: "xmark.circle.fill", value: "\(misses)", label: "Miss", tint: .gray)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .slamLiftedCard(cornerRadius: SlamDesign.cornerLarge)
    }
}

private struct HomeOverviewWidget: View {
    let fg: Double
    let streak: Int
    let points: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("All players", systemImage: "person.3.fill")
                .font(.caption.weight(.bold))
                .foregroundColor(.slamAccent)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(String(format: "%.0f", fg))
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                Text("%")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.slamAccent)
            }
            .foregroundColor(.primary)
            Text("overall FG · \(streak) best streak · \(points) pts")
                .font(.caption2.weight(.medium))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .slamLiftedCard(cornerRadius: SlamDesign.cornerLarge)
    }
}

private struct HomeMiniStatChip: View {
    let icon: String
    let value: String
    let label: String
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.caption.weight(.bold))
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.black.opacity(0.04)))
    }
}

private struct HomeChallengeSpotlightCard: View {
    let challenge: Challenge
    let onOpen: () -> Void

    private var ratio: Double {
        guard challenge.target > 0 else { return 0 }
        return min(1, Double(challenge.progress) / Double(challenge.target))
    }

    var body: some View {
        Button(action: onOpen) {
            ZStack(alignment: .bottomLeading) {
                Image("HomeChallengeArt")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .clipped()
                    .overlay(Color.black.opacity(0.28))
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "target")
                            .foregroundColor(.white)
                        Text("Active challenge")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white.opacity(0.95))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Text(challenge.name)
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                    ProgressView(value: ratio)
                        .tint(.white)
                        .background(Capsule().fill(Color.white.opacity(0.25)))
                    Text("\(challenge.progress) / \(challenge.target) makes")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white.opacity(0.95))
                }
                .padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: SlamDesign.cornerXL, style: .continuous))
        }
        .buttonStyle(.plain)
        .shadow(color: SlamDesign.shadowFloating.color, radius: SlamDesign.shadowFloating.radius, x: 0, y: SlamDesign.shadowFloating.y)
    }
}

private struct HomeNoChallengeCard: View {
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 14) {
                Image(systemName: "trophy.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Color.slamAccent)
                VStack(alignment: .leading, spacing: 4) {
                    Text("No active challenge")
                        .font(.headline)
                    Text("Create a goal and watch progress fill up as you log makes.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.slamAccent)
            }
            .padding(16)
            .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
        }
        .buttonStyle(.plain)
    }
}

private struct HomeLastSessionWidget: View {
    let session: ShootingSession
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: .top, spacing: 14) {
                Image("HomeHoop")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 86, height: 86)
                    .clipShape(RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous)
                            .stroke(SlamDesign.orangeStroke, lineWidth: 1)
                    )
                VStack(alignment: .leading, spacing: 8) {
                    Label("Latest practice", systemImage: "clock.fill")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.slamAccent)
                    Text(session.playerName)
                        .font(.headline)
                    Text(formattedRelativeDay(session.date))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                    HStack(spacing: 12) {
                        Label("\(session.totalShots) shots", systemImage: "basketball.fill")
                        Label(String(format: "%.0f%%", session.percentage), systemImage: "target")
                    }
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color.slamAccent, Color.black.opacity(0.08))
            }
            .padding(14)
            .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
        }
        .buttonStyle(.plain)
    }
}

private struct HomePlaceholderSessionCard: View {
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack {
                Image(systemName: "clock.badge.questionmark")
                    .font(.system(size: 36))
                    .foregroundStyle(Color.slamAccent)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Start a practice block")
                        .font(.headline)
                    Text("Group workout shots in a session — tap to open Practice.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(16)
            .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
        }
        .buttonStyle(.plain)
    }
}

private struct HomeRecordWidget: View {
    let record: Record
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [.slamAccent.opacity(0.35), .slamAccent.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 72, height: 72)
                    VStack(spacing: 2) {
                        Text("\(record.consecutiveMade)×")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(.slamAccent)
                        Image(systemName: record.zone.icon)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.slamAccent)
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Personal best streak")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.slamAccent)
                    Text(record.playerName)
                        .font(.headline)
                    Text("\(record.zone.rawValue) · \(record.totalMade) career makes in zone")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding(14)
            .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
        }
        .buttonStyle(.plain)
    }
}

private struct HomeActivityWidget: View {
    let shots: [Shot]
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Live feed", systemImage: "dot.radiowaves.left.and.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.primary)
                Spacer()
                Button("Open player", action: onOpen)
                    .font(.caption.weight(.bold))
                    .foregroundColor(.slamAccent)
            }
            if shots.isEmpty {
                Text("Log shots to see a live timeline here.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                let slice = Array(shots.prefix(4))
                VStack(spacing: 0) {
                    ForEach(Array(slice.enumerated()), id: \.element.id) { index, shot in
                        HStack(spacing: 12) {
                            Image(systemName: shot.zone.icon)
                                .font(.body.weight(.semibold))
                                .foregroundColor(.slamAccent)
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(Color.slamAccent.opacity(0.12)))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(shot.playerName)
                                    .font(.caption.weight(.bold))
                                Text(shot.zone.rawValue)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: shot.result.icon)
                                .foregroundColor(shot.result.color)
                            Text(formattedTime(shot.date))
                                .font(.caption2.weight(.medium))
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                        if index < slice.count - 1 {
                            Divider().opacity(0.35)
                        }
                    }
                }
            }
        }
        .padding(14)
        .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
    }
}

private struct HomeShortcutsSection: View {
    @Binding var selectedTab: Int

    private let shortcuts: [(title: String, icon: String, tab: Int)] = [
        ("Player", "person.fill", HomeTab.player.rawValue),
        ("Roster", "person.3.fill", HomeTab.players.rawValue),
        ("Practice", "clock.fill", HomeTab.practice.rawValue),
        ("Goals", "trophy.fill", HomeTab.challenges.rawValue),
        ("Stats", "chart.bar.fill", HomeTab.stats.rawValue),
        ("Settings", "gearshape.fill", HomeTab.settings.rawValue)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Shortcuts")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(shortcuts, id: \.tab) { item in
                    Button {
                        selectedTab = item.tab
                    } label: {
                        VStack(spacing: 10) {
                            Image(systemName: item.icon)
                                .font(.system(size: 26, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 56, height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [.slamAccent, .slamAccent.opacity(0.75)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                            Text(item.title)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .slamInsetCard(cornerRadius: SlamDesign.cornerMedium)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

#Preview {
    HomeView(viewModel: SlamDunkViewModel(), selectedTab: .constant(0))
}
