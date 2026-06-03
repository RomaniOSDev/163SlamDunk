//
//  ContentView.swift
//  163SlamDunk
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SlamDunkViewModel()
    @State private var selectedTab = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                mainTabs
            } else {
                OnboardingView()
            }
        }
        .animation(.easeInOut(duration: 0.28), value: hasCompletedOnboarding)
    }

    private var mainTabs: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            PlayerDashboardView(viewModel: viewModel)
                .tabItem {
                    Label("Player", systemImage: "person.fill")
                }
                .tag(1)

            PlayersView(viewModel: viewModel)
                .tabItem {
                    Label("Players", systemImage: "person.3.fill")
                }
                .tag(2)

            SessionsView(viewModel: viewModel)
                .tabItem {
                    Label("Practice", systemImage: "clock.fill")
                }
                .tag(3)

            ChallengesView(viewModel: viewModel)
                .tabItem {
                    Label("Challenges", systemImage: "trophy.fill")
                }
                .tag(4)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
                .tag(5)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(6)
        }
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
        .tint(.slamAccent)
    }
}

#Preview {
    ContentView()
}
