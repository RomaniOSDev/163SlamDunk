//
//  PracticeSessionCell.swift
//  163SlamDunk
//

import SwiftUI

struct PracticeSessionCell: View {
    let session: ShootingSession

    private var missed: Int {
        session.totalShots - session.madeShots
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.slamAccent, .slamAccent.opacity(0.65)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.playerName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(formattedSessionListDate(session.date))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formattedRelativeDay(session.date))
                        .font(.caption.weight(.bold))
                        .foregroundColor(.slamAccent)
                    Text("\(session.duration) min")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            HStack(spacing: 0) {
                sessionMetric(title: "Shots", value: "\(session.totalShots)", icon: "basketball.fill")
                divider
                sessionMetric(title: "Made", value: "\(session.madeShots)", icon: "checkmark.circle.fill", accent: true)
                divider
                sessionMetric(title: "Miss", value: "\(missed)", icon: "xmark.circle")
                divider
                sessionMetric(title: "Pts", value: "\(session.scoredPoints)", icon: "flame.fill")
            }
            .padding(.vertical, 4)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Accuracy")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(String(format: "%.1f%%", session.percentage))
                        .font(.caption.weight(.bold))
                        .foregroundColor(.slamAccent)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.black.opacity(0.07))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.slamAccent.opacity(0.85), .slamAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(8, geo.size.width * (session.percentage / 100)))
                    }
                }
                .frame(height: 8)
            }
            if let notes = session.notes, !notes.isEmpty {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "text.alignleft")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: SlamDesign.cornerSmall, style: .continuous)
                        .fill(Color.black.opacity(0.04))
                )
            }
        }
        .padding(16)
        .slamLiftedCard(cornerRadius: SlamDesign.cornerXL)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.black.opacity(0.08))
            .frame(width: 1, height: 36)
    }

    private func sessionMetric(title: String, value: String, icon: String, accent: Bool = false) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(accent ? .slamAccent : .secondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.primary)
            Text(title.uppercased())
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
