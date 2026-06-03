//
//  ZoneStatCell.swift
//  163SlamDunk
//

import SwiftUI

struct ZoneStatCell: View {
    let zone: ShotZone
    let made: Int
    let total: Int
    let percentage: Double

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(Color.black.opacity(0.06), lineWidth: 6)
                    .frame(width: 56, height: 56)
                Circle()
                    .trim(from: 0, to: total > 0 ? CGFloat(percentage / 100) : 0)
                    .stroke(
                        AngularGradient(
                            colors: [.slamAccent.opacity(0.5), .slamAccent],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))
                Image(systemName: zone.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.slamAccent)
            }
            Text("\(made)/\(total)")
                .font(.caption.weight(.semibold))
                .foregroundColor(.primary)
            Text(String(format: "%.0f%%", percentage))
                .font(.caption2.weight(.bold))
                .foregroundColor(.slamAccent)
            Text(zone.rawValue)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .slamFlatCard(cornerRadius: SlamDesign.cornerMedium)
    }
}
