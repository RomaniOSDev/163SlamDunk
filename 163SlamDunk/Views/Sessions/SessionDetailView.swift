//
//  SessionDetailView.swift
//  163SlamDunk
//

import SwiftUI

struct SessionDetailView: View {
    let sessionId: UUID
    @ObservedObject var viewModel: SlamDunkViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showAddShot = false

    private var session: ShootingSession? {
        viewModel.sessions.first { $0.id == sessionId }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let session {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            PracticeSessionCell(session: session)
                            SlamSectionHeader(
                                title: "Shot log",
                                subtitle: "\(session.totalShots) attempt(s) in this session"
                            )
                            if session.shots.isEmpty {
                                SlamEmptyState(
                                    icon: "plus.circle.dashed",
                                    title: "Log the first shot",
                                    message: "Use + to add makes and misses. They count toward this session and the player."
                                )
                            } else {
                                LazyVStack(spacing: 10) {
                                    ForEach(session.shots.sorted { $0.date > $1.date }) { shot in
                                        ShotTimelineCell(shot: shot)
                                    }
                                }
                            }
                        }
                        .padding(16)
                    }
                } else {
                    SlamEmptyState(
                        icon: "exclamationmark.triangle",
                        title: "Session missing",
                        message: "It may have been deleted. Close and return to the list."
                    )
                    .padding(24)
                }
            }
            .navigationTitle("Practice detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showAddShot = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, Color.slamAccent)
                    }
                    .accessibilityLabel("Add shot")
                    .disabled(session == nil)
                }
            }
            .sheet(isPresented: $showAddShot) {
                if let s = viewModel.sessions.first(where: { $0.id == sessionId }) {
                    AddShotView(viewModel: viewModel, playerId: s.playerId, sessionId: s.id)
                }
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }
}
