//
//  PlayerDashboardView.swift
//  163SlamDunk
//

import SwiftUI

struct PlayerDashboardView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showNewPlayerSheet = false
    @State private var showAddShot = false

    private let zoneColumns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    heroHeader

                    playerPickerCard

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            StatCard(
                                title: "Total shots",
                                value: "\(viewModel.selectedPlayer?.totalShots ?? 0)",
                                icon: "basketball.fill",
                                color: .slamAccent,
                                layout: .horizontalStrip
                            )
                            StatCard(
                                title: "Made",
                                value: "\(viewModel.selectedPlayer?.madeShots ?? 0)",
                                icon: "checkmark.circle.fill",
                                color: .slamAccent,
                                layout: .horizontalStrip
                            )
                            StatCard(
                                title: "Accuracy",
                                value: String(format: "%.1f%%", viewModel.selectedPlayer?.fieldGoalPercentage ?? 0),
                                icon: "target",
                                color: .slamAccent,
                                layout: .horizontalStrip
                            )
                            StatCard(
                                title: "Best streak",
                                value: "\(viewModel.bestStreak(for: viewModel.selectedPlayer))",
                                icon: "flame.fill",
                                color: .slamAccent,
                                layout: .horizontalStrip
                            )
                        }
                        .padding(.horizontal, 4)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        SlamSectionHeader(
                            title: "Accuracy by zone",
                            subtitle: "Per-zone makes vs attempts"
                        )
                        LazyVGrid(columns: zoneColumns, spacing: 10) {
                            ForEach(ShotZone.allCases, id: \.self) { zone in
                                let stats = viewModel.shotStats(for: viewModel.selectedPlayer, zone: zone)
                                ZoneStatCell(
                                    zone: zone,
                                    made: stats.made,
                                    total: stats.total,
                                    percentage: stats.percentage
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 4)

                    VStack(alignment: .leading, spacing: 12) {
                        SlamSectionHeader(
                            title: "Recent shots",
                            subtitle: "Long-press a row to delete"
                        )
                        let shots = viewModel.recentShots(for: viewModel.selectedPlayer)
                        if shots.isEmpty {
                            SlamEmptyState(
                                icon: "basketball",
                                title: "No shots yet",
                                message: "Tap + to log your first attempt for this player."
                            )
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(shots) { shot in
                                    ShotTimelineCell(shot: shot)
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                viewModel.deleteShot(shot)
                                            } label: {
                                                Label("Delete shot", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 96)
            }
            .refreshable {
                await MainActor.run {
                    viewModel.loadFromUserDefaults()
                }
            }

            Button {
                showAddShot = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 56))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, Color.slamAccent)
                    .shadow(color: SlamDesign.shadowLifted.color, radius: 6, x: 0, y: 3)
            }
            .padding(22)
            .disabled(viewModel.selectedPlayer == nil)
            .opacity(viewModel.selectedPlayer == nil ? 0.35 : 1)
        }
        .slamScreenChrome()
        .sheet(isPresented: $showNewPlayerSheet) {
            AddPlayerSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $showAddShot) {
            if let id = viewModel.selectedPlayerId {
                AddShotView(viewModel: viewModel, playerId: id, sessionId: nil)
            }
        }
    }

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Dashboard")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.slamAccent, .slamAccent.opacity(0.75)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            if let name = viewModel.selectedPlayer?.name {
                (Text("Playing as ") + Text(name).fontWeight(.bold))
                    .font(.title3)
                    .foregroundColor(.primary)
            } else {
                Text("Select a player to see stats")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: SlamDesign.cornerXL, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.slamAccent.opacity(0.18),
                            Color.slamAccent.opacity(0.08),
                            Color.white
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: SlamDesign.cornerXL, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.slamAccent.opacity(0.35), SlamDesign.orangeStroke.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: SlamDesign.shadowLifted.color, radius: 8, x: 0, y: 3)
    }

    private var playerPickerCard: some View {
        Menu {
            ForEach(viewModel.players) { player in
                Button {
                    viewModel.selectedPlayerId = player.id
                } label: {
                    Label(
                        player.name,
                        systemImage: viewModel.selectedPlayerId == player.id ? "checkmark.circle.fill" : "person"
                    )
                }
            }
            Divider()
            Button {
                showNewPlayerSheet = true
            } label: {
                Label("New player", systemImage: "person.badge.plus")
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active player")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                    Text(viewModel.selectedPlayer?.name ?? "Choose player")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.slamAccent)
                }
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.slamAccent)
            }
            .padding(16)
            .slamLiftedCard(cornerRadius: SlamDesign.cornerLarge)
        }
    }
}
