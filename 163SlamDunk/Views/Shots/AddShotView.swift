//
//  AddShotView.swift
//  163SlamDunk
//

import SwiftUI

struct AddShotView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    let playerId: UUID
    var sessionId: UUID?
    @Environment(\.dismiss) private var dismiss

    @State private var zone: ShotZone = .paint
    @State private var result: ShotResult = .made
    @State private var isGameShot = false
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    Section {
                        Picker("Shot zone", selection: $zone) {
                            ForEach(ShotZone.allCases, id: \.self) { z in
                                Text(z.rawValue).tag(z)
                            }
                        }
                        .accentColor(.slamAccent)
                        Picker("Result", selection: $result) {
                            Text("Made").tag(ShotResult.made)
                            Text("Missed").tag(ShotResult.missed)
                        }
                        .pickerStyle(.segmented)
                        .accentColor(.slamAccent)
                    }
                    Section(header: Text("Context").foregroundColor(.gray)) {
                        Toggle("In a game", isOn: $isGameShot)
                            .tint(.slamAccent)
                        TextField("Notes", text: $notes)
                            .foregroundColor(.black)
                            .accentColor(.slamAccent)
                    }
                }
                .scrollContentBackground(.hidden)

                SlamPrimaryButton(title: "Save shot", action: saveShot)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            }
            .navigationTitle("New shot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }

    private func saveShot() {
        let trimmed = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let note = trimmed.isEmpty ? nil : trimmed
        if let sessionId {
            viewModel.addShotToSession(
                sessionId: sessionId,
                zone: zone,
                result: result,
                isGameShot: isGameShot,
                notes: note
            )
        } else {
            viewModel.addShot(
                to: playerId,
                zone: zone,
                result: result,
                isGameShot: isGameShot,
                notes: note
            )
        }
        dismiss()
    }
}
