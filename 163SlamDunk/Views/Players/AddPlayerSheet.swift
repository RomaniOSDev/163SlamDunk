//
//  AddPlayerSheet.swift
//  163SlamDunk
//

import SwiftUI

struct AddPlayerSheet: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var numberText = ""
    @State private var position: String?

    private let positions = ["PG", "SG", "SF", "PF", "C"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .foregroundColor(.black)
                        .accentColor(.slamAccent)
                    TextField("Number (optional)", text: $numberText)
                        .keyboardType(.numberPad)
                        .foregroundColor(.black)
                        .accentColor(.slamAccent)
                    Picker("Position", selection: $position) {
                        Text("None").tag(nil as String?)
                        ForEach(positions, id: \.self) { p in
                            Text(p).tag(Optional(p))
                        }
                    }
                    .accentColor(.slamAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("New player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        let num = Int(numberText.trimmingCharacters(in: .whitespacesAndNewlines))
                        viewModel.addPlayer(name: trimmed, number: num, position: position)
                        dismiss()
                    }
                    .foregroundColor(.slamAccent)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }
}
