//
//  BasketballModels.swift
//  163SlamDunk
//

import SwiftUI

enum ShotZone: String, CaseIterable, Codable {
    case paint = "Paint"
    case midRange = "Mid-range"
    case threePoint = "Three-point"
    case freeThrow = "Free throw"

    var icon: String {
        switch self {
        case .paint: return "square.fill"
        case .midRange: return "circle.fill"
        case .threePoint: return "triangle.fill"
        case .freeThrow: return "circle"
        }
    }

    var points: Int {
        switch self {
        case .paint, .midRange: return 2
        case .threePoint: return 3
        case .freeThrow: return 1
        }
    }
}

enum ShotResult: String, CaseIterable, Codable {
    case made = "Made"
    case missed = "Missed"

    var color: Color {
        switch self {
        case .made: return .slamAccent
        case .missed: return .gray
        }
    }

    var icon: String {
        switch self {
        case .made: return "checkmark.circle.fill"
        case .missed: return "xmark.circle.fill"
        }
    }
}

struct Shot: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    var zone: ShotZone
    var result: ShotResult
    var playerName: String
    var isGameShot: Bool
    var notes: String?
}

struct Player: Identifiable, Codable {
    let id: UUID
    var name: String
    var number: Int?
    var position: String?
    var isFavorite: Bool
    let createdAt: Date
    var shots: [Shot]

    var totalShots: Int { shots.count }
    var madeShots: Int { shots.filter { $0.result == .made }.count }

    var fieldGoalPercentage: Double {
        guard totalShots > 0 else { return 0 }
        return Double(madeShots) / Double(totalShots) * 100
    }
}

struct Game: Identifiable, Codable {
    let id: UUID
    let date: Date
    var opponent: String
    var location: String
    var result: String?
    var finalScore: String?
    var shots: [Shot]
    var notes: String?
}

struct ShootingSession: Identifiable, Codable {
    let id: UUID
    let date: Date
    var playerId: UUID
    var playerName: String
    var shots: [Shot]
    var duration: Int
    var notes: String?

    var totalShots: Int { shots.count }
    var madeShots: Int { shots.filter { $0.result == .made }.count }

    var percentage: Double {
        guard totalShots > 0 else { return 0 }
        return Double(madeShots) / Double(totalShots) * 100
    }

    var scoredPoints: Int {
        shots.filter { $0.result == .made }.reduce(0) { $0 + $1.zone.points }
    }
}

struct Challenge: Identifiable, Codable {
    let id: UUID
    var name: String
    var target: Int
    var zone: ShotZone?
    var deadline: Date?
    var isCompleted: Bool
    var progress: Int
    let createdAt: Date
}

struct Record: Identifiable, Codable {
    let id: UUID
    var playerId: UUID
    var playerName: String
    var zone: ShotZone
    var consecutiveMade: Int
    var totalMade: Int
    var date: Date
}
