//
//  HealthKitManager.swift
//  Foot Buddy
//
//  HealthKit integration for importing runs
//

import Foundation
import HealthKit
import Combine

@MainActor
class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    
    private let healthStore = HKHealthStore()
    
    @Published var isAuthorized = false
    @Published var recentWorkouts: [HKWorkout] = []
    @Published var isLoading = false
    
    // MARK: - Authorization
    
    var isHealthKitAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    func requestAuthorization() async -> Bool {
        guard isHealthKitAvailable else { return false }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.workoutType(),
            HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning)!
        ]
        
        do {
            try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
            isAuthorized = true
            return true
        } catch {
            print("HealthKit authorization failed: \(error)")
            return false
        }
    }
    
    // MARK: - Fetch Workouts
    
    func fetchRecentRunningWorkouts(limit: Int = 10) async {
        guard isHealthKitAvailable else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        let workoutType = HKObjectType.workoutType()
        let runningPredicate = HKQuery.predicateForWorkouts(with: .running)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        
        do {
            let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKSample], Error>) in
                let query = HKSampleQuery(
                    sampleType: workoutType,
                    predicate: runningPredicate,
                    limit: limit,
                    sortDescriptors: [sortDescriptor]
                ) { _, samples, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: samples ?? [])
                    }
                }
                healthStore.execute(query)
            }
            
            recentWorkouts = samples.compactMap { $0 as? HKWorkout }
        } catch {
            print("Failed to fetch workouts: \(error)")
            recentWorkouts = []
        }
    }
    
    // MARK: - Convert Workout to Run
    
    func convertWorkoutToRun(_ workout: HKWorkout) -> Run {
        let distanceInMiles: Double
        if let distance = workout.totalDistance {
            distanceInMiles = distance.doubleValue(for: .mile())
        } else {
            distanceInMiles = 0
        }
        
        let durationInSeconds = Int(workout.duration)
        
        // Determine run type based on distance
        let runType: RunType
        if distanceInMiles <= 1.5 {
            runType = .mileRun
        } else if distanceInMiles <= 5 {
            runType = .shortRun
        } else {
            runType = .longRun
        }
        
        return Run(
            date: workout.startDate,
            distanceMiles: distanceInMiles,
            totalTimeSeconds: durationInSeconds,
            runType: runType,
            walkData: .none,
            notes: "Imported from Apple Health",
            isFromHealthKit: true
        )
    }
}

// MARK: - Workout Extension for Display
extension HKWorkout {
    var distanceInMiles: Double {
        totalDistance?.doubleValue(for: .mile()) ?? 0
    }
    
    var distanceFormatted: String {
        String(format: "%.2f mi", distanceInMiles)
    }
    
    var durationFormatted: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    var paceFormatted: String {
        guard distanceInMiles > 0 else { return "--:--" }
        let paceSeconds = Int(duration / distanceInMiles)
        let minutes = paceSeconds / 60
        let seconds = paceSeconds % 60
        return String(format: "%d:%02d/mi", minutes, seconds)
    }
    
    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: startDate)
    }
}

