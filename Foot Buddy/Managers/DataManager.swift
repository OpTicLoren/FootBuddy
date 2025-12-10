//
//  DataManager.swift
//  Foot Buddy
//
//  Handles persistence and data operations
//

import Foundation
import SwiftUI
import Combine

@MainActor
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    // MARK: - Published Properties
    @Published var runs: [Run] = []
    @Published var races: [Race] = []
    @Published var activeRace: Race?
    
    // MARK: - User Defaults Keys
    private let runsKey = "footbuddy_runs"
    private let racesKey = "footbuddy_races"
    private let activeRaceIdKey = "footbuddy_active_race_id"
    
    // MARK: - Initialization
    init() {
        loadData()
    }
    
    // MARK: - Data Persistence
    
    private func loadData() {
        // Load runs
        if let runsData = UserDefaults.standard.data(forKey: runsKey),
           let decodedRuns = try? JSONDecoder().decode([Run].self, from: runsData) {
            runs = decodedRuns.sorted { $0.date > $1.date }
        }
        
        // Load races
        if let racesData = UserDefaults.standard.data(forKey: racesKey),
           let decodedRaces = try? JSONDecoder().decode([Race].self, from: racesData) {
            races = decodedRaces.sorted { $0.date > $1.date }
        }
        
        // Load active race
        if let activeRaceId = UserDefaults.standard.string(forKey: activeRaceIdKey),
           let uuid = UUID(uuidString: activeRaceId) {
            activeRace = races.first { $0.id == uuid }
        }
    }
    
    private func saveRuns() {
        if let encoded = try? JSONEncoder().encode(runs) {
            UserDefaults.standard.set(encoded, forKey: runsKey)
        }
    }
    
    private func saveRaces() {
        if let encoded = try? JSONEncoder().encode(races) {
            UserDefaults.standard.set(encoded, forKey: racesKey)
        }
    }
    
    private func saveActiveRace() {
        if let race = activeRace {
            UserDefaults.standard.set(race.id.uuidString, forKey: activeRaceIdKey)
        } else {
            UserDefaults.standard.removeObject(forKey: activeRaceIdKey)
        }
    }
    
    // MARK: - Run Operations
    
    func addRun(_ run: Run) {
        runs.insert(run, at: 0)
        runs.sort { $0.date > $1.date }
        saveRuns()
    }
    
    func updateRun(_ run: Run) {
        if let index = runs.firstIndex(where: { $0.id == run.id }) {
            runs[index] = run
            runs.sort { $0.date > $1.date }
            saveRuns()
        }
    }
    
    func deleteRun(_ run: Run) {
        runs.removeAll { $0.id == run.id }
        saveRuns()
    }
    
    func deleteRun(at offsets: IndexSet) {
        runs.remove(atOffsets: offsets)
        saveRuns()
    }
    
    // MARK: - Race Operations
    
    func addRace(_ race: Race) {
        var newRace = race
        if race.isActive {
            // Deactivate other races
            for i in races.indices {
                races[i].isActive = false
            }
            activeRace = newRace
        }
        races.insert(newRace, at: 0)
        races.sort { $0.date > $1.date }
        saveRaces()
        saveActiveRace()
    }
    
    func updateRace(_ race: Race) {
        if let index = races.firstIndex(where: { $0.id == race.id }) {
            races[index] = race
            if race.isActive {
                // Deactivate other races
                for i in races.indices where races[i].id != race.id {
                    races[i].isActive = false
                }
                activeRace = race
            } else if activeRace?.id == race.id {
                activeRace = nil
            }
            races.sort { $0.date > $1.date }
            saveRaces()
            saveActiveRace()
        }
    }
    
    func deleteRace(_ race: Race) {
        races.removeAll { $0.id == race.id }
        if activeRace?.id == race.id {
            activeRace = nil
        }
        saveRaces()
        saveActiveRace()
    }
    
    func setActiveRace(_ race: Race?) {
        // Deactivate all races
        for i in races.indices {
            races[i].isActive = false
        }
        
        // Activate selected race
        if let race = race, let index = races.firstIndex(where: { $0.id == race.id }) {
            races[index].isActive = true
            activeRace = races[index]
        } else {
            activeRace = nil
        }
        
        saveRaces()
        saveActiveRace()
    }
    
    // MARK: - Analytics
    
    /// Get runs filtered by type
    func runs(ofType type: RunType) -> [Run] {
        runs.filter { $0.runType == type }
    }
    
    /// Get personal record for a run type
    func personalRecord(for type: RunType) -> Run? {
        runs(ofType: type).min { $0.paceSecondsPerMile < $1.paceSecondsPerMile }
    }
    
    /// Check if a run is a personal record
    func isPersonalRecord(_ run: Run) -> Bool {
        guard let pr = personalRecord(for: run.runType) else { return true }
        return run.paceSecondsPerMile <= pr.paceSecondsPerMile
    }
    
    /// Get pace comparison for a run against goal pace
    func paceComparison(for run: Run) -> PaceComparison? {
        guard let race = activeRace else { return nil }
        
        let goalPace = race.goalPaceSecondsPerMile
        let actualPace = run.paceSecondsPerMile
        let difference = abs(actualPace - goalPace)
        
        // Check if it's a PR first
        if isPersonalRecord(run) && runs(ofType: run.runType).count > 1 {
            return PaceComparison(
                status: .personalRecord,
                goalPaceSeconds: goalPace,
                actualPaceSeconds: actualPace
            )
        }
        
        if actualPace < goalPace {
            return PaceComparison(
                status: .faster(seconds: difference),
                goalPaceSeconds: goalPace,
                actualPaceSeconds: actualPace
            )
        } else if actualPace > goalPace {
            return PaceComparison(
                status: .slower(seconds: difference),
                goalPaceSeconds: goalPace,
                actualPaceSeconds: actualPace
            )
        } else {
            return PaceComparison(
                status: .onPace,
                goalPaceSeconds: goalPace,
                actualPaceSeconds: actualPace
            )
        }
    }
    
    /// Get runs that didn't involve walking
    func runsWithoutWalking() -> [Run] {
        runs.filter { !$0.walkData.didWalk }
    }
    
    /// Total miles run
    var totalMiles: Double {
        runs.reduce(0) { $0 + $1.distanceMiles }
    }
    
    /// Total runs count
    var totalRuns: Int {
        runs.count
    }
    
    /// Average pace across all runs
    var averagePace: Int? {
        guard !runs.isEmpty else { return nil }
        let totalPace = runs.reduce(0) { $0 + $1.paceSecondsPerMile }
        return totalPace / runs.count
    }
    
    /// Check if charts should be unlocked (10+ runs)
    var chartsUnlocked: Bool {
        runs.count >= 10
    }
}

