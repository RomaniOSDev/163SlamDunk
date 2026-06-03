//
//  StatCard.swift
//  163SlamDunk
//

import SwiftUI

struct StatCard: View {
    enum Layout { case horizontalStrip, gridTile }

    let title: String
    let value: String
    let icon: String
    let color: Color
    var layout: Layout = .gridTile

    var body: some View {
        Group {
            switch layout {
            case .horizontalStrip:
                horizontalContent
                    .frame(width: 158, alignment: .leading)
            case .gridTile:
                verticalContent
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(layout == .horizontalStrip ? 14 : 16)
        .slamCard(cornerRadius: SlamDesign.cornerLarge, style: layout == .horizontalStrip ? .lifted : .floating)
    }

    private var verticalContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                iconBadge
                Spacer(minLength: 0)
            }
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.black)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(title.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)
                .tracking(0.6)
        }
    }

    private var horizontalContent: some View {
        HStack(spacing: 12) {
            iconBadge
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundColor(.black)
            }
            Spacer(minLength: 0)
        }
    }

    private var iconBadge: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.35), color.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: layout == .gridTile ? 44 : 40, height: layout == .gridTile ? 44 : 40)
            Image(systemName: icon)
                .font(.system(size: layout == .gridTile ? 18 : 16, weight: .semibold))
                .foregroundColor(color)
        }
    }
}
