//
//  StatsView.swift
//  163SlamDunk
//

import Charts
import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: SlamDunkViewModel

    private let grid = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var maxTopFG: Double {
        viewModel.topPlayers.map(\.percentage).max() ?? 1
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    SlamSectionHeader(
                        title: "Team totals",
                        subtitle: "Across every player on this device"
                    )
                    .padding(.horizontal, 16)

                    LazyVGrid(columns: grid, spacing: 12) {
                        StatCard(
                            title: "Total shots",
                            value: "\(viewModel.totalShots)",
                            icon: "basketball.fill",
                            color: .slamAccent,
                            layout: .gridTile
                        )
                        StatCard(
                            title: "Overall accuracy",
                            value: String(format: "%.1f%%", viewModel.overallPercentage),
                            icon: "target",
                            color: .slamAccent,
                            layout: .gridTile
                        )
                        StatCard(
                            title: "Best streak",
                            value: "\(viewModel.globalBestStreak)",
                            icon: "flame.fill",
                            color: .slamAccent,
                            layout: .gridTile
                        )
                        StatCard(
                            title: "Total points",
                            value: "\(viewModel.totalPoints)",
                            icon: "trophy.fill",
                            color: .slamAccent,
                            layout: .gridTile
                        )
                    }
                    .padding(.horizontal, 16)

                    VStack(alignment: .leading, spacing: 14) {
                        SlamSectionHeader(
                            title: "Accuracy trend",
                            subtitle: "Last 7 days · all players"
                        )
                        Chart {
                            ForEach(viewModel.weeklyProgress) { data in
                                LineMark(
                                    x: .value("Day", data.day),
                                    y: .value("Accuracy", data.percentage)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.slamAccent.opacity(0.55), Color.slamAccent],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                                PointMark(
                                    x: .value("Day", data.day),
                                    y: .value("Accuracy", data.percentage)
                                )
                                .foregroundStyle(Color.slamAccent)
                            }
                            RuleMark(y: .value("Even", 50))
                                .foregroundStyle(Color.black.opacity(0.08))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        }
                        .chartYScale(domain: 0...100)
                        .chartYAxis {
                            AxisMarks(position: .leading, values: .automatic(desiredCount: 5)) { _ in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                    .foregroundStyle(Color.black.opacity(0.06))
                                AxisValueLabel()
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel()
                                    .font(.caption2.weight(.medium))
                            }
                        }
                        .frame(height: 220)
                    }
                    .padding(18)
                    .slamElevatedCard(cornerRadius: SlamDesign.cornerXL)
                    .padding(.horizontal, 16)

                    VStack(alignment: .leading, spacing: 12) {
                        SlamSectionHeader(
                            title: "Top players",
                            subtitle: "Minimum one shot · sorted by FG%"
                        )
                        if viewModel.topPlayers.isEmpty {
                            Text("No data yet.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(Array(viewModel.topPlayers.enumerated()), id: \.element.id) { index, player in
                                TopPlayerRow(
                                    rank: index + 1,
                                    name: player.name,
                                    percentage: player.percentage,
                                    shots: player.shots,
                                    barRatio: maxTopFG > 0 ? player.percentage / maxTopFG : 0
                                )
                                if index < viewModel.topPlayers.count - 1 {
                                    Divider().opacity(0.35)
                                }
                            }
                        }
                    }
                    .padding(18)
                    .slamElevatedCard(cornerRadius: SlamDesign.cornerXL)
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 12)
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }
}
