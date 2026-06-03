//
//  SessionsView.swift
//  163SlamDunk
//

import SwiftUI

struct SessionsView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showStartSession = false
    @State private var detailSessionId: UUID?
    @State private var sessionFilter: SessionListFilter = .all

    enum SessionListFilter: Hashable {
        case all
        case player(UUID)
    }

    private var displayedSessions: [ShootingSession] {
        var list = viewModel.sessions
        if case .player(let id) = sessionFilter {
            list = list.filter { $0.playerId == id }
        }
        return list.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if viewModel.sessions.isEmpty {
                        SlamEmptyState(
                            icon: "clock.badge.checkmark",
                            title: "No practice sessions",
                            message: "Start a session to group shots for a workout. Shots still count on the player card."
                        )
                        .listRowInsets(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else if displayedSessions.isEmpty {
                        SlamEmptyState(
                            icon: "line.3.horizontal.decrease.circle",
                            title: "Nothing for this filter",
                            message: "Choose another player or show all practices."
                        )
                        .listRowInsets(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(displayedSessions) { session in
                            PracticeSessionCell(session: session)
                                .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    detailSessionId = session.id
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.deleteSession(session)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                } header: {
                    SlamSectionHeader(
                        title: "Sessions",
                        subtitle: filterSubtitle
                    )
                    .padding(.vertical, 4)
                }

                Section {
                    SlamPrimaryButton(title: "Start practice") {
                        showStartSession = true
                    }
                    .listRowInsets(EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .navigationTitle("Practice")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            sessionFilter = .all
                        } label: {
                            HStack {
                                Text("All players")
                                Spacer(minLength: 8)
                                if sessionFilter == .all {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.slamAccent)
                                }
                            }
                        }
                        if !viewModel.players.isEmpty {
                            Divider()
                            ForEach(viewModel.players) { p in
                                Button {
                                    sessionFilter = .player(p.id)
                                } label: {
                                    HStack {
                                        Text(p.name)
                                        Spacer(minLength: 8)
                                        if isPlayerFilter(p.id) {
                                            Image(systemName: "checkmark")
                                                .foregroundColor(.slamAccent)
                                        }
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                    }
                    .accessibilityLabel("Filter by player")
                }
            }
            .sheet(isPresented: $showStartSession) {
                StartSessionSheet(viewModel: viewModel)
            }
            .sheet(item: Binding(
                get: { detailSessionId.map { SessionSheetItem(id: $0) } },
                set: { detailSessionId = $0?.id }
            )) { item in
                SessionDetailView(sessionId: item.id, viewModel: viewModel)
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }

    private var filterSubtitle: String {
        switch sessionFilter {
        case .all:
            return "\(viewModel.sessions.count) session(s)"
        case .player(let id):
            let name = viewModel.players.first(where: { $0.id == id })?.name ?? "Player"
            let n = viewModel.sessions.filter { $0.playerId == id }.count
            return "\(name) · \(n) session(s)"
        }
    }

    private func isPlayerFilter(_ id: UUID) -> Bool {
        if case .player(let pid) = sessionFilter { return pid == id }
        return false
    }
}

private struct SessionSheetItem: Identifiable {
    let id: UUID
}
