//
//  HealthKitImportView.swift
//  Foot Buddy
//
//  Import runs from Apple Health
//

import SwiftUI
import HealthKit

struct HealthKitImportView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @StateObject private var healthKitManager = HealthKitManager.shared
    
    @State private var selectedWorkout: HKWorkout?
    @State private var showingRunEditor = false
    @State private var pendingRun: Run?
    @State private var showingAuthorizationAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.background
                    .ignoresSafeArea()
                
                if !healthKitManager.isHealthKitAvailable {
                    healthKitUnavailableView
                } else if !healthKitManager.isAuthorized {
                    authorizationRequestView
                } else if healthKitManager.isLoading {
                    loadingView
                } else if healthKitManager.recentWorkouts.isEmpty {
                    noWorkoutsView
                } else {
                    workoutsList
                }
            }
            .navigationTitle("Import from Health")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(ThemeColors.textSecondary)
                }
                
                if healthKitManager.isAuthorized {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task {
                                await healthKitManager.fetchRecentRunningWorkouts()
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(ThemeColors.accent)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingRunEditor) {
                if let run = pendingRun {
                    AddEditRunView(run: run, isFromTimer: true) {
                        pendingRun = nil
                    }
                }
            }
            .task {
                if healthKitManager.isAuthorized {
                    await healthKitManager.fetchRecentRunningWorkouts()
                }
            }
        }
        .presentationDetents([.large])
    }
    
    // MARK: - HealthKit Unavailable View
    private var healthKitUnavailableView: some View {
        VStack(spacing: 24) {
            Image(systemName: "heart.slash")
                .font(.system(size: 50))
                .foregroundColor(ThemeColors.textTertiary)
            
            VStack(spacing: 8) {
                Text("HealthKit Unavailable")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("HealthKit is not available on this device")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }
    
    // MARK: - Authorization Request View
    private var authorizationRequestView: some View {
        VStack(spacing: 32) {
            Image(systemName: "heart.text.square")
                .font(.system(size: 60))
                .foregroundColor(ThemeColors.accent)
            
            VStack(spacing: 12) {
                Text("Connect to Apple Health")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("Import your running workouts directly from Apple Health to save time and ensure accuracy.")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                FeatureRow(icon: "figure.run", text: "Import running workouts")
                FeatureRow(icon: "clock", text: "Automatic time tracking")
                FeatureRow(icon: "map", text: "Distance from GPS")
                FeatureRow(icon: "pencil", text: "Edit before saving")
            }
            .padding()
            .background(ThemeColors.cardBackground)
            .cornerRadius(16)
            
            Button {
                Task {
                    let authorized = await healthKitManager.requestAuthorization()
                    if authorized {
                        await healthKitManager.fetchRecentRunningWorkouts()
                    } else {
                        showingAuthorizationAlert = true
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "heart.fill")
                    Text("Connect to Health")
                }
                .font(.headline)
                .foregroundColor(ThemeColors.background)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(ThemeColors.accentGradient)
                .cornerRadius(12)
            }
        }
        .padding()
        .alert("Authorization Required", isPresented: $showingAuthorizationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please enable Health access in Settings > Privacy > Health > Foot Buddy")
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(ThemeColors.accent)
            
            Text("Loading workouts...")
                .font(.subheadline)
                .foregroundColor(ThemeColors.textSecondary)
        }
    }
    
    // MARK: - No Workouts View
    private var noWorkoutsView: some View {
        VStack(spacing: 24) {
            Image(systemName: "figure.run")
                .font(.system(size: 50))
                .foregroundColor(ThemeColors.textTertiary)
            
            VStack(spacing: 8) {
                Text("No Running Workouts")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("No recent running workouts found in Apple Health")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }
    
    // MARK: - Workouts List
    private var workoutsList: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Select a workout to import")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                ForEach(healthKitManager.recentWorkouts, id: \.uuid) { workout in
                    WorkoutRowView(workout: workout) {
                        pendingRun = healthKitManager.convertWorkoutToRun(workout)
                        showingRunEditor = true
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(ThemeColors.accent)
                .frame(width: 30)
            
            Text(text)
                .foregroundColor(ThemeColors.textPrimary)
            
            Spacer()
            
            Image(systemName: "checkmark")
                .foregroundColor(ThemeColors.paceAhead)
        }
    }
}

// MARK: - Workout Row View
struct WorkoutRowView: View {
    let workout: HKWorkout
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(ThemeColors.accent.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "figure.run")
                        .font(.title2)
                        .foregroundColor(ThemeColors.accent)
                }
                
                // Details
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.dateFormatted)
                        .font(.headline)
                        .foregroundColor(ThemeColors.textPrimary)
                    
                    HStack(spacing: 12) {
                        Label(workout.distanceFormatted, systemImage: "map")
                        Label(workout.durationFormatted, systemImage: "clock")
                    }
                    .font(.caption)
                    .foregroundColor(ThemeColors.textSecondary)
                }
                
                Spacer()
                
                // Pace
                VStack(alignment: .trailing, spacing: 4) {
                    Text(workout.paceFormatted)
                        .font(.system(.headline, design: .monospaced))
                        .foregroundColor(ThemeColors.accent)
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(ThemeColors.textTertiary)
                }
            }
            .padding()
            .background(ThemeColors.cardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(ThemeColors.border, lineWidth: 0.5)
            )
        }
    }
}

#Preview {
    HealthKitImportView()
        .environmentObject(DataManager.shared)
}

