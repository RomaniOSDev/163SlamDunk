//
//  ShotTimelineCell.swift
//  163SlamDunk
//

import SwiftUI

struct ShotTimelineCell: View {
    let shot: Shot

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous)
                .fill(shot.result == .made ? Color.slamAccent.opacity(0.12) : Color.black.opacity(0.05))
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: shot.zone.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.slamAccent)
                )
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: shot.result.icon)
                        .font(.system(size: 14))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(shot.result.color)
                        .offset(x: 4, y: 4)
                }
            VStack(alignment: .leading, spacing: 6) {
                Text(shot.zone.rawValue)
                    .font(.headline)
                    .foregroundColor(.primary)
                HStack(spacing: 6) {
                    SlamChip(text: "\(shot.zone.points) pts", prominent: true)
                    if shot.isGameShot {
                        SlamChip(text: "Game")
                    }
                    if let notes = shot.notes, !notes.isEmpty {
                        Label("Note", systemImage: "note.text")
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.secondary)
                            .labelStyle(.iconOnly)
                    }
                }
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 4) {
                Text(formattedTime(shot.date))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)
                Text(formattedRelativeDay(shot.date))
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(14)
        .slamLiftedCard(cornerRadius: SlamDesign.cornerLarge)
    }
}
