//
//  AddChallengeSheet.swift
//  163SlamDunk
//

import SwiftUI

struct AddChallengeSheet: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var targetText = "10"
    @State private var limitZone = false
    @State private var zone: ShotZone = .threePoint
    @State private var hasDeadline = false
    @State private var deadline = Date().addingTimeInterval(86400 * 7)

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Challenge name", text: $name)
                        .foregroundColor(.black)
                        .accentColor(.slamAccent)
                    TextField("Target makes", text: $targetText)
                        .keyboardType(.numberPad)
                        .foregroundColor(.black)
                        .accentColor(.slamAccent)
                    Toggle("Limit to one zone", isOn: $limitZone)
                        .tint(.slamAccent)
                    if limitZone {
                        Picker("Zone", selection: $zone) {
                            ForEach(ShotZone.allCases, id: \.self) { z in
                                Text(z.rawValue).tag(z)
                            }
                        }
                        .accentColor(.slamAccent)
                    }
                }
                Section {
                    Toggle("Deadline", isOn: $hasDeadline)
                        .tint(.slamAccent)
                    if hasDeadline {
                        DatePicker("Due date", selection: $deadline, displayedComponents: .date)
                            .accentColor(.slamAccent)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("New challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        let target = Int(targetText) ?? 0
                        guard !trimmed.isEmpty, target > 0 else { return }
                        let challenge = Challenge(
                            id: UUID(),
                            name: trimmed,
                            target: target,
                            zone: limitZone ? zone : nil,
                            deadline: hasDeadline ? deadline : nil,
                            isCompleted: false,
                            progress: 0,
                            createdAt: Date()
                        )
                        viewModel.addChallenge(challenge)
                        dismiss()
                    }
                    .foregroundColor(.slamAccent)
                }
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }
}
