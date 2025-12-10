//
//  Run.swift
//  Foot Buddy
//
//  Created by Loren Harrison Franck on 12/9/25.
//

import Foundation
import SwiftUI

// MARK: - Run Type
enum RunType: String, Codable, CaseIterable, Identifiable {
    case longRun = "Long Run"
    case shortRun = "Short Run"
    case mileRun = "Mile Run"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .longRun: return "figure.run"
        case .shortRun: return "figure.walk"
        case .mileRun: return "bolt.fill"
        }
    }
}

// MARK: - Walk Data
struct WalkData: Codable, Equatable {
    var didWalk: Bool
    var minutesWalked: Double?
    var distanceWalked: Double? // in miles
    
    static let none = WalkData(didWalk: false, minutesWalked: nil, distanceWalked: nil)
}

// MARK: - Run Model
struct Run: Identifiable, Codable, Equatable {
    var id: UUID
    var date: Date
    var distanceMiles: Double
    var totalTimeSeconds: Int // Store as seconds for precision
    var runType: RunType
    var walkData: WalkData
    var notes: String
    var isFromHealthKit: Bool
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        distanceMiles: Double = 0,
        totalTimeSeconds: Int = 0,
        runType: RunType = .shortRun,
        walkData: WalkData = .none,
        notes: String = "",
        isFromHealthKit: Bool = false
    ) {
        self.id = id
        self.date = date
        self.distanceMiles = distanceMiles
        self.totalTimeSeconds = totalTimeSeconds
        self.runType = runType
        self.walkData = walkData
        self.notes = notes
        self.isFromHealthKit = isFromHealthKit
    }
    
    // MARK: - Computed Properties
    
    /// Pace in seconds per mile
    var paceSecondsPerMile: Int {
        guard distanceMiles > 0 else { return 0 }
        return Int(Double(totalTimeSeconds) / distanceMiles)
    }
    
    /// Formatted pace string (e.g., "9:15")
    var paceFormatted: String {
        let pace = paceSecondsPerMile
        let minutes = pace / 60
        let seconds = pace % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    /// Formatted total time string (e.g., "1:45:30" or "45:30")
    var totalTimeFormatted: String {
        let hours = totalTimeSeconds / 3600
        let minutes = (totalTimeSeconds % 3600) / 60
        let seconds = totalTimeSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    /// Formatted distance (e.g., "5.2 mi")
    var distanceFormatted: String {
        if distanceMiles == floor(distanceMiles) {
            return String(format: "%.0f mi", distanceMiles)
        } else {
            return String(format: "%.2f mi", distanceMiles)
        }
    }
    
    /// Date formatted for display
    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    var shortDateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

// MARK: - Pace Comparison
struct PaceComparison {
    enum Status {
        case faster(seconds: Int)
        case slower(seconds: Int)
        case onPace
        case personalRecord
    }
    
    let status: Status
    let goalPaceSeconds: Int
    let actualPaceSeconds: Int
    
    var differenceFormatted: String {
        switch status {
        case .faster(let seconds), .slower(let seconds):
            let minutes = seconds / 60
            let secs = seconds % 60
            if minutes > 0 {
                return String(format: "%d:%02d", minutes, secs)
            } else {
                return String(format: "0:%02d", secs)
            }
        case .onPace, .personalRecord:
            return "0:00"
        }
    }
    
    var color: Color {
        switch status {
        case .faster: return ThemeColors.paceAhead
        case .slower: return ThemeColors.paceBehind
        case .onPace: return ThemeColors.textSecondary
        case .personalRecord: return ThemeColors.personalRecord
        }
    }
    
    var icon: String {
        switch status {
        case .faster: return "arrow.up"
        case .slower: return "arrow.down"
        case .onPace: return "equal"
        case .personalRecord: return "star.fill"
        }
    }
    
    var label: String {
        switch status {
        case .faster: return "▲ \(differenceFormatted) faster"
        case .slower: return "▼ \(differenceFormatted) slower"
        case .onPace: return "On pace"
        case .personalRecord: return "★ PR"
        }
    }
}

