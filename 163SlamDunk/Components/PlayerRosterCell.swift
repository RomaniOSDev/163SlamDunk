//
//  PlayerRosterCell.swift
//  163SlamDunk
//

import SwiftUI

struct PlayerRosterCell: View {
    let player: Player
    var isSelected: Bool

    private var initials: String {
        String(player.name.prefix(1)).uppercased()
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.slamAccent.opacity(0.28), Color.slamAccent.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 54, height: 54)
                    .overlay(
                        Circle()
                            .stroke(isSelected ? Color.slamAccent : Color.clear, lineWidth: 3)
                    )
                Text(initials)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.slamAccent)
                if player.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.slamAccent)
                        .padding(4)
                        .background(Circle().fill(Color.white))
                        .offset(x: 6, y: -6)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(player.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                HStack(spacing: 6) {
                    if let number = player.number {
                        SlamChip(text: "#\(number)")
                    }
                    if let position = player.position {
                        SlamChip(text: position, prominent: true)
                    }
                    if player.totalShots == 0 {
                        SlamChip(text: "No shots yet")
                    }
                }
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 6) {
                Text(String(format: "%.1f%%", player.fieldGoalPercentage))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.slamAccent)
                GeometryReader { geo in
                    let ratio = player.totalShots > 0 ? Double(player.madeShots) / Double(player.totalShots) : 0
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.black.opacity(0.06))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.slamAccent.opacity(0.85), Color.slamAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(4, geo.size.width * ratio))
                    }
                }
                .frame(width: 72, height: 5)
                Text("\(player.totalShots) shots")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.secondary)
            }
            Image(systemName: isSelected ? "checkmark.circle.fill" : "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isSelected ? .slamAccent : Color.black.opacity(0.22))
        }
        .padding(14)
        .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
        .overlay(alignment: .leading) {
            if isSelected {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(Color.slamAccent)
                    .frame(width: 4)
                    .padding(.vertical, 12)
                    .padding(.leading, 4)
            }
        }
    }
}
