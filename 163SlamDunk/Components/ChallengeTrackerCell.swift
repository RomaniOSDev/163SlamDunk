//
//  ChallengeTrackerCell.swift
//  163SlamDunk
//

import SwiftUI

struct ChallengeTrackerCell: View {
    let challenge: Challenge

    private var progressRatio: Double {
        guard challenge.target > 0 else { return 0 }
        return min(1, Double(challenge.progress) / Double(challenge.target))
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: SlamDesign.cornerMedium, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.slamAccent.opacity(0.22), Color.slamAccent.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 52, height: 52)
                Image(systemName: challenge.isCompleted ? "trophy.fill" : "target")
                    .font(.title2.weight(.semibold))
                    .foregroundColor(.slamAccent)
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(challenge.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    Spacer(minLength: 8)
                    if challenge.isCompleted {
                        Text("Done")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.slamAccent.opacity(0.15)))
                            .foregroundColor(.slamAccent)
                    }
                }
                if let zone = challenge.zone {
                    HStack(spacing: 6) {
                        Image(systemName: zone.icon)
                            .font(.caption2.weight(.bold))
                        Text(zone.rawValue)
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundColor(.secondary)
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Progress")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(challenge.progress) / \(challenge.target)")
                            .font(.caption.weight(.bold))
                            .monospacedDigit()
                            .foregroundColor(.slamAccent)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.black.opacity(0.07))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.slamAccent.opacity(0.55), .slamAccent],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(10, geo.size.width * progressRatio))
                        }
                    }
                    .frame(height: 10)
                }
                if let deadline = challenge.deadline {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .font(.caption2)
                        Text("Due \(formattedShortDate(deadline))")
                            .font(.caption.weight(.medium))
                    }
                    .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
        .opacity(challenge.isCompleted ? 0.88 : 1)
    }
}
