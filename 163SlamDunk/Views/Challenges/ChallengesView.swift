//
//  ChallengesView.swift
//  163SlamDunk
//

import SwiftUI

struct ChallengesView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showAddChallengeSheet = false
    @State private var filter: ChallengeFilter = .active

    enum ChallengeFilter: String, CaseIterable {
        case active = "Active"
        case completed = "Done"
        case all = "All"
    }

    private var displayedChallenges: [Challenge] {
        let base: [Challenge]
        switch filter {
        case .active:
            base = viewModel.challenges.filter { !$0.isCompleted }
        case .completed:
            base = viewModel.challenges.filter(\.isCompleted)
        case .all:
            base = viewModel.challenges
        }
        return base.sorted { a, b in
            if a.isCompleted != b.isCompleted { return !a.isCompleted && b.isCompleted }
            let ad = a.deadline ?? .distantFuture
            let bd = b.deadline ?? .distantFuture
            if ad != bd { return ad < bd }
            return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Filter", selection: $filter) {
                    ForEach(ChallengeFilter.allCases, id: \.self) { f in
                        Text(f.rawValue).tag(f)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                List {
                    Section {
                        if viewModel.challenges.isEmpty {
                            SlamEmptyState(
                                icon: "trophy",
                                title: "No challenges",
                                message: "Set a target (e.g. 100 threes) and progress updates when you log makes."
                            )
                            .listRowInsets(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        } else if displayedChallenges.isEmpty {
                            SlamEmptyState(
                                icon: "tray",
                                title: "Nothing here",
                                message: "Switch the filter or add a new challenge."
                            )
                            .listRowInsets(EdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        } else {
                            ForEach(displayedChallenges) { challenge in
                                ChallengeTrackerCell(challenge: challenge)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button(role: .destructive) {
                                            viewModel.deleteChallenge(challenge)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                        if !challenge.isCompleted {
                                            Button {
                                                viewModel.completeChallenge(challenge)
                                            } label: {
                                                Label("Complete", systemImage: "checkmark")
                                            }
                                            .tint(.slamAccent)
                                        }
                                    }
                            }
                        }
                    } header: {
                        SlamSectionHeader(
                            title: "Challenges",
                            subtitle: "\(viewModel.challenges.count) total"
                        )
                        .padding(.vertical, 4)
                    }

                    Section {
                        SlamSecondaryButton(title: "New challenge") {
                            showAddChallengeSheet = true
                        }
                        .listRowInsets(EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Challenges")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddChallengeSheet) {
                AddChallengeSheet(viewModel: viewModel)
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }
}
