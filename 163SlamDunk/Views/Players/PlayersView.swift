//
//  PlayersView.swift
//  163SlamDunk
//

import SwiftUI

struct PlayersView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showAddPlayerSheet = false
    @State private var searchText = ""
    @State private var sort: PlayerSort = .name

    enum PlayerSort: String, CaseIterable, Identifiable {
        case name = "Name"
        case accuracy = "Accuracy"
        case shots = "Volume"
        case recent = "Newest"
        var id: String { rawValue }
    }

    private var displayedPlayers: [Player] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        var list = viewModel.players.filter { q.isEmpty || $0.name.lowercased().contains(q) }
        switch sort {
        case .name:
            list.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .accuracy:
            list.sort { $0.fieldGoalPercentage > $1.fieldGoalPercentage }
        case .shots:
            list.sort { $0.totalShots > $1.totalShots }
        case .recent:
            list.sort { $0.createdAt > $1.createdAt }
        }
        return list
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if viewModel.players.isEmpty {
                        SlamEmptyState(
                            icon: "person.3.sequence",
                            title: "No players",
                            message: "Create a roster to start tracking shots and practice sessions."
                        )
                        .listRowInsets(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else if displayedPlayers.isEmpty {
                        SlamEmptyState(
                            icon: "magnifyingglass",
                            title: "No matches",
                            message: "Try a different search or clear the filter."
                        )
                        .listRowInsets(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(displayedPlayers) { player in
                            PlayerRosterCell(
                                player: player,
                                isSelected: viewModel.selectedPlayerId == player.id
                            )
                            .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewModel.selectedPlayerId = player.id
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    viewModel.deletePlayer(player)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                Button {
                                    viewModel.toggleFavoritePlayer(player)
                                } label: {
                                    Label("Favorite", systemImage: "star.fill")
                                }
                                .tint(.slamAccent)
                            }
                        }
                    }
                } header: {
                    SlamSectionHeader(
                        title: "Roster",
                        subtitle: "\(viewModel.players.count) player(s)"
                    )
                    .padding(.vertical, 4)
                }

                Section {
                    SlamPrimaryButton(title: "Add player") {
                        showAddPlayerSheet = true
                    }
                    .listRowInsets(EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .navigationTitle("Players")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search by name")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Section("Sort by") {
                            ForEach(PlayerSort.allCases) { option in
                                Button {
                                    sort = option
                                } label: {
                                    HStack {
                                        Text(option.rawValue)
                                        Spacer(minLength: 8)
                                        if sort == option {
                                            Image(systemName: "checkmark")
                                                .font(.caption.weight(.bold))
                                                .foregroundColor(.slamAccent)
                                        }
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                    }
                    .accessibilityLabel("Sort options")
                }
            }
            .sheet(isPresented: $showAddPlayerSheet) {
                AddPlayerSheet(viewModel: viewModel)
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }
}
