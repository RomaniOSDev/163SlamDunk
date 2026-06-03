//
//  TopPlayerRow.swift
//  163SlamDunk
//

import SwiftUI

struct TopPlayerRow: View {
    let rank: Int
    let name: String
    let percentage: Double
    let shots: Int
    var barRatio: Double

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.18))
                    .frame(width: 32, height: 32)
                Text("\(rank)")
                    .font(.caption.weight(.black))
                    .foregroundColor(rankColor)
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.primary)
                    Spacer()
                    Text(String(format: "%.1f%%", percentage))
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.slamAccent)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.black.opacity(0.06))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.slamAccent.opacity(0.88), Color.slamAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(6, geo.size.width * barRatio))
                    }
                }
                .frame(height: 5)
                Text("\(shots) shots logged")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }

    private var rankColor: Color {
        switch rank {
        case 1: return .slamAccent
        case 2: return Color.orange.opacity(0.85)
        default: return .secondary
        }
    }
}
