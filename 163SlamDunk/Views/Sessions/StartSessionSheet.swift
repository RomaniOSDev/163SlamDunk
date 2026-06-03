//
//  StartSessionSheet.swift
//  163SlamDunk
//

import SwiftUI

struct StartSessionSheet: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPlayerId: UUID?
    @State private var duration = 30
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if viewModel.players.isEmpty {
                        Text("Add a player first.")
                            .foregroundColor(.gray)
                    } else {
                        Picker("Player", selection: $selectedPlayerId) {
                            ForEach(viewModel.players) { p in
                                Text(p.name).tag(Optional(p.id))
                            }
                        }
                        .accentColor(.slamAccent)
                    }
                    Stepper("Duration: \(duration) min", value: $duration, in: 5...240, step: 5)
                        .foregroundColor(.black)
                    TextField("Notes (optional)", text: $notes)
                        .foregroundColor(.black)
                        .accentColor(.slamAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Start practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        guard let pid = selectedPlayerId ?? viewModel.players.first?.id else { return }
                        let trimmed = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        viewModel.startEmptySession(
                            playerId: pid,
                            duration: duration,
                            notes: trimmed.isEmpty ? nil : trimmed
                        )
                        dismiss()
                    }
                    .foregroundColor(.slamAccent)
                    .disabled(viewModel.players.isEmpty)
                }
            }
        }
        .slamScreenChrome()
        .onAppear {
            selectedPlayerId = viewModel.selectedPlayerId ?? viewModel.players.first?.id
        }
        .tint(.slamAccent)
    }
}
