//
//  ContentView.swift
//  Foot Buddy
//
//  Created by Loren Harrison Franck on 12/9/25.
//

import SwiftUI

struct ContentView: View {
    @State private var showLaunchScreen = true
    
    var body: some View {
        ZStack {
            MainTabView()
                .opacity(showLaunchScreen ? 0 : 1)
            
            if showLaunchScreen {
                LaunchScreen()
                    .transition(.opacity)
            }
        }
        .onAppear {
            // Show launch screen for 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation(.easeOut(duration: 0.5)) {
                    showLaunchScreen = false
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
