//
//  SlamDunkViewModel.swift
//  163SlamDunk
//

import Combine
import Foundation

@MainActor
final class SlamDunkViewModel: ObservableObject {
    @Published var players: [Player] = []
    @Published var sessions: [ShootingSession] = []
    @Published var challenges: [Challenge] = []
    @Published var records: [Record] = []

    @Published var selectedPlayerId: UUID?

    var selectedPlayer: Player? {
        guard let selectedPlayerId else { return nil }
        return players.first { $0.id == selectedPlayerId }
    }

    var totalShots: Int {
        players.reduce(0) { $0 + $1.totalShots }
    }

    var totalPoints: Int {
        players.flatMap(\.shots)
            .filter { $0.result == .made }
            .reduce(0) { $0 + $1.zone.points }
    }

    var overallPercentage: Double {
        let total = totalShots
        let made = players.reduce(0) { $0 + $1.madeShots }
        guard total > 0 else { return 0 }
        return Double(made) / Double(total) * 100
    }

    var globalBestStreak: Int {
        var maxStreak = 0
        var currentStreak = 0
        let allShots = players.flatMap(\.shots).sorted { $0.date < $1.date }
        for shot in allShots {
            if shot.result == .made {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }
        return maxStreak
    }

    struct WeeklyProgress: Identifiable {
        let id: String
        let day: String
        let percentage: Double
    }

    var weeklyProgress: [WeeklyProgress] {
        let calendar = Calendar.current
        let today = Date()
        let weekDays = (0..<7).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }.reversed()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "EEE"
        return weekDays.map { date in
            let dayShots = players.flatMap(\.shots).filter { calendar.isDate($0.date, inSameDayAs: date) }
            let made = dayShots.filter { $0.result == .made }.count
            let total = dayShots.count
            let percentage = total > 0 ? Double(made) / Double(total) * 100 : 0
            let label = formatter.string(from: date)
            return WeeklyProgress(id: ISO8601DateFormatter().string(from: date), day: label, percentage: percentage)
        }
    }

    struct TopPlayer: Identifiable {
        let id: UUID
        let name: String
        let percentage: Double
        let shots: Int
    }

    var topPlayers: [TopPlayer] {
        players
            .filter { $0.totalShots > 0 }
            .map { TopPlayer(id: $0.id, name: $0.name, percentage: $0.fieldGoalPercentage, shots: $0.totalShots) }
            .sorted { $0.percentage > $1.percentage }
            .prefix(5)
            .map { $0 }
    }

    func shotStats(for player: Player?, zone: ShotZone) -> (total: Int, made: Int, percentage: Double) {
        guard let player else { return (0, 0, 0) }
        let zoneShots = player.shots.filter { $0.zone == zone }
        let total = zoneShots.count
        let made = zoneShots.filter { $0.result == .made }.count
        let percentage = total > 0 ? Double(made) / Double(total) * 100 : 0
        return (total, made, percentage)
    }

    func recentShots(for player: Player?) -> [Shot] {
        guard let player else { return [] }
        return Array(player.shots.sorted { $0.date > $1.date }.prefix(20))
    }

    func bestStreak(for player: Player?) -> Int {
        guard let player else { return 0 }
        var maxStreak = 0
        var currentStreak = 0
        for shot in player.shots.sorted(by: { $0.date < $1.date }) {
            if shot.result == .made {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }
        return maxStreak
    }

    func addPlayer(name: String, number: Int?, position: String?) {
        let newPlayer = Player(
            id: UUID(),
            name: name,
            number: number,
            position: position,
            isFavorite: false,
            createdAt: Date(),
            shots: []
        )
        players.append(newPlayer)
        selectedPlayerId = newPlayer.id
        saveToUserDefaults()
    }

    func deletePlayer(_ player: Player) {
        players.removeAll { $0.id == player.id }
        sessions.removeAll { $0.playerId == player.id }
        records.removeAll { $0.playerId == player.id }
        if selectedPlayerId == player.id {
            selectedPlayerId = players.first?.id
        }
        saveToUserDefaults()
    }

    func toggleFavoritePlayer(_ player: Player) {
        if let index = players.firstIndex(where: { $0.id == player.id }) {
            players[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func addShot(to playerId: UUID, zone: ShotZone, result: ShotResult, isGameShot: Bool, notes: String?) {
        guard let playerIndex = players.firstIndex(where: { $0.id == playerId }) else { return }
        let shot = Shot(
            id: UUID(),
            date: Date(),
            zone: zone,
            result: result,
            playerName: players[playerIndex].name,
            isGameShot: isGameShot,
            notes: notes
        )
        players[playerIndex].shots.append(shot)
        updateChallenges(with: shot)
        checkRecords(for: playerId, with: shot)
        saveToUserDefaults()
    }

    func deleteShot(_ shot: Shot) {
        for i in players.indices {
            players[i].shots.removeAll { $0.id == shot.id }
        }
        for i in sessions.indices {
            sessions[i].shots.removeAll { $0.id == shot.id }
        }
        saveToUserDefaults()
    }

    func addSession(_ session: ShootingSession) {
        sessions.append(session)
        guard let pi = players.firstIndex(where: { $0.id == session.playerId }) else {
            saveToUserDefaults()
            return
        }
        for shot in session.shots where !players[pi].shots.contains(where: { $0.id == shot.id }) {
            players[pi].shots.append(shot)
            updateChallenges(with: shot)
            checkRecords(for: session.playerId, with: shot)
        }
        saveToUserDefaults()
    }

    func startEmptySession(playerId: UUID, duration: Int, notes: String?) {
        guard let p = players.first(where: { $0.id == playerId }) else { return }
        let session = ShootingSession(
            id: UUID(),
            date: Date(),
            playerId: playerId,
            playerName: p.name,
            shots: [],
            duration: duration,
            notes: notes
        )
        sessions.append(session)
        saveToUserDefaults()
    }

    func addShotToSession(sessionId: UUID, zone: ShotZone, result: ShotResult, isGameShot: Bool, notes: String?) {
        guard let si = sessions.firstIndex(where: { $0.id == sessionId }),
              let pi = players.firstIndex(where: { $0.id == sessions[si].playerId }) else { return }
        let shot = Shot(
            id: UUID(),
            date: Date(),
            zone: zone,
            result: result,
            playerName: players[pi].name,
            isGameShot: isGameShot,
            notes: notes
        )
        sessions[si].shots.append(shot)
        players[pi].shots.append(shot)
        updateChallenges(with: shot)
        checkRecords(for: players[pi].id, with: shot)
        saveToUserDefaults()
    }

    func deleteSession(_ session: ShootingSession) {
        sessions.removeAll { $0.id == session.id }
        saveToUserDefaults()
    }

    func addChallenge(_ challenge: Challenge) {
        challenges.append(challenge)
        saveToUserDefaults()
    }

    func deleteChallenge(_ challenge: Challenge) {
        challenges.removeAll { $0.id == challenge.id }
        saveToUserDefaults()
    }

    func completeChallenge(_ challenge: Challenge) {
        if let index = challenges.firstIndex(where: { $0.id == challenge.id }) {
            challenges[index].isCompleted = true
            saveToUserDefaults()
        }
    }

    private func updateChallenges(with shot: Shot) {
        for i in challenges.indices where !challenges[i].isCompleted {
            if let zone = challenges[i].zone, shot.zone != zone { continue }
            if shot.result == .made {
                challenges[i].progress += 1
                if challenges[i].progress >= challenges[i].target {
                    challenges[i].isCompleted = true
                }
            }
        }
        saveToUserDefaults()
    }

    private func checkRecords(for playerId: UUID, with shot: Shot) {
        guard let player = players.first(where: { $0.id == playerId }) else { return }
        let zoneShots = player.shots.filter { $0.zone == shot.zone }.sorted { $0.date < $1.date }
        var currentStreak = 0
        for s in zoneShots.reversed() {
            if s.result == .made {
                currentStreak += 1
            } else {
                break
            }
        }
        let existingRecord = records.first { $0.playerId == playerId && $0.zone == shot.zone }
        if currentStreak > (existingRecord?.consecutiveMade ?? 0) {
            let newRecord = Record(
                id: existingRecord?.id ?? UUID(),
                playerId: playerId,
                playerName: player.name,
                zone: shot.zone,
                consecutiveMade: currentStreak,
                totalMade: zoneShots.filter { $0.result == .made }.count,
                date: Date()
            )
            if existingRecord == nil {
                records.append(newRecord)
            } else if let index = records.firstIndex(where: { $0.id == existingRecord!.id }) {
                records[index] = newRecord
            }
            saveToUserDefaults()
        }
    }

    // MARK: - Home hub

    var shotsLoggedToday: Int {
        let cal = Calendar.current
        let today = Date()
        return players.flatMap(\.shots).filter { cal.isDate($0.date, inSameDayAs: today) }.count
    }

    var makesTodayCount: Int {
        let cal = Calendar.current
        let today = Date()
        return players.flatMap(\.shots).filter { cal.isDate($0.date, inSameDayAs: today) && $0.result == .made }.count
    }

    var missesTodayCount: Int {
        max(0, shotsLoggedToday - makesTodayCount)
    }

    var primaryActiveChallenge: Challenge? {
        challenges
            .filter { !$0.isCompleted }
            .sorted {
                let ad = $0.deadline ?? .distantFuture
                let bd = $1.deadline ?? .distantFuture
                if ad != bd { return ad < bd }
                return $0.createdAt > $1.createdAt
            }
            .first
    }

    var latestSession: ShootingSession? {
        sessions.max(by: { $0.date < $1.date })
    }

    var recentShotsGlobally: [Shot] {
        Array(players.flatMap(\.shots).sorted { $0.date > $1.date }.prefix(8))
    }

    var practicesTodayCount: Int {
        let cal = Calendar.current
        return sessions.filter { cal.isDate($0.date, inSameDayAs: Date()) }.count
    }

    var spotlightRecord: Record? {
        records.max(by: { $0.consecutiveMade < $1.consecutiveMade })
    }

    private let playersKey = "slamdunk_players"
    private let sessionsKey = "slamdunk_sessions"
    private let challengesKey = "slamdunk_challenges"
    private let recordsKey = "slamdunk_records"

    func saveToUserDefaults() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(players) {
            UserDefaults.standard.set(encoded, forKey: playersKey)
        }
        if let encoded = try? encoder.encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: sessionsKey)
        }
        if let encoded = try? encoder.encode(challenges) {
            UserDefaults.standard.set(encoded, forKey: challengesKey)
        }
        if let encoded = try? encoder.encode(records) {
            UserDefaults.standard.set(encoded, forKey: recordsKey)
        }
    }

    func loadFromUserDefaults() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: playersKey),
           let decoded = try? decoder.decode([Player].self, from: data) {
            players = decoded
        }
        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? decoder.decode([ShootingSession].self, from: data) {
            sessions = decoded
        }
        if let data = UserDefaults.standard.data(forKey: challengesKey),
           let decoded = try? decoder.decode([Challenge].self, from: data) {
            challenges = decoded
        }
        if let data = UserDefaults.standard.data(forKey: recordsKey),
           let decoded = try? decoder.decode([Record].self, from: data) {
            records = decoded
        }
        if players.isEmpty {
            loadDemoData()
        }
        if selectedPlayerId == nil || !players.contains(where: { $0.id == selectedPlayerId }) {
            selectedPlayerId = players.first?.id
        }
    }

    private func loadDemoData() {
        let player = Player(
            id: UUID(),
            name: "Michael",
            number: 23,
            position: "SG",
            isFavorite: true,
            createdAt: Date(),
            shots: []
        )
        players = [player]
        let shot1 = Shot(
            id: UUID(),
            date: Date().addingTimeInterval(-3600 * 24),
            zone: .threePoint,
            result: .made,
            playerName: player.name,
            isGameShot: true,
            notes: "Clutch shot"
        )
        let shot2 = Shot(
            id: UUID(),
            date: Date().addingTimeInterval(-3600 * 48),
            zone: .midRange,
            result: .made,
            playerName: player.name,
            isGameShot: false,
            notes: nil
        )
        let shot3 = Shot(
            id: UUID(),
            date: Date().addingTimeInterval(-3600 * 72),
            zone: .paint,
            result: .missed,
            playerName: player.name,
            isGameShot: false,
            notes: nil
        )
        players[0].shots = [shot1, shot2, shot3]
        let challenge = Challenge(
            id: UUID(),
            name: "100 three-pointers",
            target: 100,
            zone: .threePoint,
            deadline: Date().addingTimeInterval(86400 * 30),
            isCompleted: false,
            progress: 15,
            createdAt: Date()
        )
        challenges = [challenge]
        let record = Record(
            id: UUID(),
            playerId: player.id,
            playerName: player.name,
            zone: .threePoint,
            consecutiveMade: 5,
            totalMade: 12,
            date: Date()
        )
        records = [record]
        saveToUserDefaults()
    }
}
