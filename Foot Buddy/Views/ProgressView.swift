//
//  ProgressView.swift
//  Foot Buddy
//
//  Charts and progress tracking
//

import SwiftUI
import Charts

struct ProgressTabView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedView: ViewType = .stats
    @State private var selectedRunType: RunType?
    
    enum ViewType: String, CaseIterable {
        case stats = "Stats"
        case chart = "Chart"
    }
    
    var filteredRuns: [Run] {
        if let type = selectedRunType {
            return dataManager.runs.filter { $0.runType == type }
        }
        return dataManager.runs
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemeColors.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // View type picker
                        viewTypePicker
                        
                        if selectedView == .stats {
                            statsView
                        } else {
                            chartView
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Progress")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - View Type Picker
    private var viewTypePicker: some View {
        Picker("View", selection: $selectedView) {
            ForEach(ViewType.allCases, id: \.self) { type in
                Text(type.rawValue).tag(type)
            }
        }
        .pickerStyle(.segmented)
    }
    
    // MARK: - Stats View
    private var statsView: some View {
        VStack(spacing: 20) {
            // Overview stats
            overviewStatsCard
            
            // PRs by category
            prsCard
            
            // Recent activity
            recentActivityCard
        }
    }
    
    // MARK: - Overview Stats Card
    private var overviewStatsCard: some View {
        VStack(spacing: 16) {
            Text("Overview")
                .font(.headline)
                .foregroundColor(ThemeColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                StatBox(
                    title: "Total Runs",
                    value: "\(dataManager.totalRuns)",
                    icon: "figure.run"
                )
                
                StatBox(
                    title: "Total Miles",
                    value: String(format: "%.1f", dataManager.totalMiles),
                    icon: "map"
                )
                
                if let avgPace = dataManager.averagePace {
                    let mins = avgPace / 60
                    let secs = avgPace % 60
                    StatBox(
                        title: "Avg Pace",
                        value: String(format: "%d:%02d", mins, secs),
                        icon: "speedometer"
                    )
                }
                
                StatBox(
                    title: "No-Walk Runs",
                    value: "\(dataManager.runsWithoutWalking().count)",
                    icon: "checkmark.circle"
                )
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - PRs Card
    private var prsCard: some View {
        VStack(spacing: 16) {
            Text("Personal Records")
                .font(.headline)
                .foregroundColor(ThemeColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(RunType.allCases) { type in
                if let pr = dataManager.personalRecord(for: type) {
                    PRRow(runType: type, run: pr)
                } else {
                    PRRow(runType: type, run: nil)
                }
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Recent Activity Card
    private var recentActivityCard: some View {
        VStack(spacing: 16) {
            Text("Recent Activity")
                .font(.headline)
                .foregroundColor(ThemeColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if dataManager.runs.isEmpty {
                Text("No runs yet")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textTertiary)
                    .padding()
            } else {
                // Last 7 days activity
                let last7Days = lastNDaysRuns(7)
                
                HStack(spacing: 4) {
                    ForEach(0..<7, id: \.self) { dayOffset in
                        let date = Calendar.current.date(byAdding: .day, value: -6 + dayOffset, to: Date())!
                        let hasRun = last7Days.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
                        
                        VStack(spacing: 4) {
                            Circle()
                                .fill(hasRun ? ThemeColors.paceAhead : ThemeColors.elevatedBackground)
                                .frame(width: 32, height: 32)
                            
                            Text(dayAbbreviation(for: date))
                                .font(.caption2)
                                .foregroundColor(ThemeColors.textTertiary)
                        }
                    }
                }
                
                Text("\(last7Days.count) runs in the last 7 days")
                    .font(.caption)
                    .foregroundColor(ThemeColors.textSecondary)
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Chart View
    private var chartView: some View {
        VStack(spacing: 20) {
            if !dataManager.chartsUnlocked {
                chartLockedView
            } else {
                // Run type filter
                runTypeFilter
                
                // Pace over time chart
                paceChartCard
                
                // Distance chart
                distanceChartCard
            }
        }
    }
    
    // MARK: - Chart Locked View
    private var chartLockedView: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.fill")
                .font(.system(size: 50))
                .foregroundColor(ThemeColors.textTertiary)
            
            VStack(spacing: 8) {
                Text("Charts Locked")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(ThemeColors.textPrimary)
                
                Text("Log at least 10 runs to unlock charts")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            // Progress indicator
            VStack(spacing: 8) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(ThemeColors.elevatedBackground)
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(ThemeColors.accent)
                            .frame(width: geometry.size.width * CGFloat(min(dataManager.totalRuns, 10)) / 10, height: 8)
                    }
                }
                .frame(height: 8)
                
                Text("\(dataManager.totalRuns)/10 runs")
                    .font(.caption)
                    .foregroundColor(ThemeColors.textTertiary)
            }
            .padding(.horizontal, 40)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
    
    // MARK: - Run Type Filter
    private var runTypeFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedRunType == nil) {
                    selectedRunType = nil
                }
                
                ForEach(RunType.allCases) { type in
                    FilterChip(title: type.rawValue, isSelected: selectedRunType == type) {
                        selectedRunType = type
                    }
                }
            }
        }
    }
    
    // MARK: - Pace Chart Card
    private var paceChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pace Over Time")
                .font(.headline)
                .foregroundColor(ThemeColors.textSecondary)
            
            if filteredRuns.count >= 2 {
                Chart {
                    ForEach(filteredRuns.reversed()) { run in
                        LineMark(
                            x: .value("Date", run.date),
                            y: .value("Pace", Double(run.paceSecondsPerMile) / 60.0)
                        )
                        .foregroundStyle(ThemeColors.accent)
                        .interpolationMethod(.catmullRom)
                        
                        PointMark(
                            x: .value("Date", run.date),
                            y: .value("Pace", Double(run.paceSecondsPerMile) / 60.0)
                        )
                        .foregroundStyle(dataManager.isPersonalRecord(run) ? ThemeColors.personalRecord : ThemeColors.accent)
                        .symbolSize(dataManager.isPersonalRecord(run) ? 100 : 50)
                    }
                    
                    // Goal pace line if active race exists
                    if let race = dataManager.activeRace {
                        RuleMark(y: .value("Goal", Double(race.goalPaceSecondsPerMile) / 60.0))
                            .foregroundStyle(ThemeColors.paceAhead.opacity(0.5))
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 5]))
                            .annotation(position: .top, alignment: .trailing) {
                                Text("Goal")
                                    .font(.caption2)
                                    .foregroundColor(ThemeColors.paceAhead)
                            }
                    }
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(ThemeColors.border)
                        AxisValueLabel {
                            if let pace = value.as(Double.self) {
                                let mins = Int(pace)
                                let secs = Int((pace - Double(mins)) * 60)
                                Text("\(mins):\(String(format: "%02d", secs))")
                                    .font(.caption2)
                                    .foregroundColor(ThemeColors.textTertiary)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(ThemeColors.border)
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(date, format: .dateTime.month(.abbreviated).day())
                                    .font(.caption2)
                                    .foregroundColor(ThemeColors.textTertiary)
                            }
                        }
                    }
                }
                .frame(height: 200)
            } else {
                Text("Need at least 2 runs to show chart")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Distance Chart Card
    private var distanceChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Distance Over Time")
                .font(.headline)
                .foregroundColor(ThemeColors.textSecondary)
            
            if filteredRuns.count >= 2 {
                Chart {
                    ForEach(filteredRuns.reversed()) { run in
                        BarMark(
                            x: .value("Date", run.date),
                            y: .value("Distance", run.distanceMiles)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [ThemeColors.twilight, ThemeColors.accent],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .cornerRadius(4)
                    }
                }
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(ThemeColors.border)
                        AxisValueLabel {
                            if let distance = value.as(Double.self) {
                                Text("\(String(format: "%.1f", distance)) mi")
                                    .font(.caption2)
                                    .foregroundColor(ThemeColors.textTertiary)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(ThemeColors.border)
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(date, format: .dateTime.month(.abbreviated).day())
                                    .font(.caption2)
                                    .foregroundColor(ThemeColors.textTertiary)
                            }
                        }
                    }
                }
                .frame(height: 200)
            } else {
                Text("Need at least 2 runs to show chart")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Helpers
    
    private func lastNDaysRuns(_ n: Int) -> [Run] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -(n-1), to: calendar.startOfDay(for: Date()))!
        return dataManager.runs.filter { $0.date >= startDate }
    }
    
    private func dayAbbreviation(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return String(formatter.string(from: date).prefix(1))
    }
}

// MARK: - Stat Box
struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(ThemeColors.accent)
            
            Text(value)
                .font(.system(.title2, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(ThemeColors.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(ThemeColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(ThemeColors.elevatedBackground)
        .cornerRadius(12)
    }
}

// MARK: - PR Row
struct PRRow: View {
    let runType: RunType
    let run: Run?
    
    var body: some View {
        HStack {
            Image(systemName: runType.icon)
                .font(.title3)
                .foregroundColor(ThemeColors.textTertiary)
                .frame(width: 30)
            
            Text(runType.rawValue)
                .foregroundColor(ThemeColors.textPrimary)
            
            Spacer()
            
            if let run = run {
                VStack(alignment: .trailing, spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(ThemeColors.personalRecord)
                        
                        Text("\(run.paceFormatted)/mi")
                            .font(.system(.headline, design: .monospaced))
                            .foregroundColor(ThemeColors.personalRecord)
                    }
                    
                    Text(run.shortDateFormatted)
                        .font(.caption2)
                        .foregroundColor(ThemeColors.textTertiary)
                }
            } else {
                Text("No runs yet")
                    .font(.subheadline)
                    .foregroundColor(ThemeColors.textTertiary)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? ThemeColors.accent : ThemeColors.cardBackground)
                .foregroundColor(isSelected ? ThemeColors.background : ThemeColors.textSecondary)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : ThemeColors.border, lineWidth: 0.5)
                )
        }
    }
}

#Preview {
    ProgressTabView()
        .environmentObject(DataManager.shared)
}

