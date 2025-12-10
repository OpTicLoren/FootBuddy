//
//  MainTabView.swift
//  Foot Buddy
//
//  Main navigation structure
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var selectedTab: Tab = .runs
    
    enum Tab: String, CaseIterable {
        case runs = "Runs"
        case timer = "Timer"
        case race = "Race"
        case progress = "Progress"
    }
    
    var body: some View {
        ZStack {
            ThemeColors.backgroundGradient
                .ignoresSafeArea()
            
            TabView(selection: $selectedTab) {
                RunLogView()
                    .tag(Tab.runs)
                    .tabItem {
                        Label("Runs", systemImage: "list.bullet")
                    }
                
                TimerView()
                    .tag(Tab.timer)
                    .tabItem {
                        Label("Timer", systemImage: "timer")
                    }
                
                RaceView()
                    .tag(Tab.race)
                    .tabItem {
                        Label("Race", systemImage: "flag.checkered")
                    }
                
                ProgressTabView()
                    .tag(Tab.progress)
                    .tabItem {
                        Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
                    }
            }
            .tint(ThemeColors.accent)
        }
        .environmentObject(dataManager)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    MainTabView()
}

