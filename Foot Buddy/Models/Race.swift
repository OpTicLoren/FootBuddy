//
//  Race.swift
//  Foot Buddy
//
//  Created by Loren Harrison Franck on 12/9/25.
//

import Foundation

// MARK: - Race Type
enum RaceType: String, Codable, CaseIterable, Identifiable {
    case fiveK = "5K"
    case tenK = "10K"
    case halfMarathon = "Half Marathon"
    case fullMarathon = "Marathon"
    
    var id: String { rawValue }
    
    var distanceMiles: Double {
        switch self {
        case .fiveK: return 3.1
        case .tenK: return 6.2
        case .halfMarathon: return 13.1
        case .fullMarathon: return 26.2
        }
    }
    
    var shortName: String {
        switch self {
        case .fiveK: return "5K"
        case .tenK: return "10K"
        case .halfMarathon: return "Half"
        case .fullMarathon: return "Full"
        }
    }
}

// MARK: - Race Model
struct Race: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var location: String
    var date: Date
    var raceType: RaceType
    var goalTimeSeconds: Int // Goal finish time in seconds
    var shoes: String
    var allTimePRSeconds: Int? // Personal record for this race type in seconds
    var isActive: Bool // The race you're currently training for
    
    init(
        id: UUID = UUID(),
        name: String = "",
        location: String = "",
        date: Date = Date(),
        raceType: RaceType = .halfMarathon,
        goalTimeSeconds: Int = 0,
        shoes: String = "",
        allTimePRSeconds: Int? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.location = location
        self.date = date
        self.raceType = raceType
        self.goalTimeSeconds = goalTimeSeconds
        self.shoes = shoes
        self.allTimePRSeconds = allTimePRSeconds
        self.isActive = isActive
    }
    
    // MARK: - Computed Properties
    
    /// Goal pace in seconds per mile
    var goalPaceSecondsPerMile: Int {
        guard raceType.distanceMiles > 0 else { return 0 }
        return Int(Double(goalTimeSeconds) / raceType.distanceMiles)
    }
    
    /// Formatted goal pace (e.g., "9:09")
    var goalPaceFormatted: String {
        let pace = goalPaceSecondsPerMile
        let minutes = pace / 60
        let seconds = pace % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    /// Formatted goal time (e.g., "2:00:00")
    var goalTimeFormatted: String {
        formatTime(seconds: goalTimeSeconds)
    }
    
    /// Formatted PR time
    var prTimeFormatted: String? {
        guard let pr = allTimePRSeconds else { return nil }
        return formatTime(seconds: pr)
    }
    
    /// Days until race
    var daysUntilRace: Int {
        let calendar = Calendar.current
        let now = calendar.startOfDay(for: Date())
        let raceDay = calendar.startOfDay(for: date)
        let components = calendar.dateComponents([.day], from: now, to: raceDay)
        return max(0, components.day ?? 0)
    }
    
    /// Weeks until race
    var weeksUntilRace: Int {
        daysUntilRace / 7
    }
    
    /// Is race in the past?
    var isPast: Bool {
        date < Date()
    }
    
    /// Countdown display string
    var countdownDisplay: String {
        if isPast {
            return "Race completed"
        }
        let days = daysUntilRace
        if days == 0 {
            return "Race day!"
        } else if days == 1 {
            return "1 day"
        } else if days < 7 {
            return "\(days) days"
        } else {
            let weeks = weeksUntilRace
            let remainingDays = days % 7
            if remainingDays == 0 {
                return "\(weeks) week\(weeks == 1 ? "" : "s")"
            } else {
                return "\(weeks)w \(remainingDays)d"
            }
        }
    }
    
    /// Race date formatted
    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
    
    // MARK: - Helper
    
    private func formatTime(seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%d:%02d", minutes, secs)
        }
    }
}

