//
//  MainTab.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/07/26.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
                }
                .tag(0)

            NewsView()
                .tabItem {
                    Label("News", systemImage: selectedTab == 1 ? "newspaper.fill" : "newspaper")
                }
                .tag(1)

            CalendarView()
                .tabItem {
                    Label("Events", systemImage: selectedTab == 2 ? "calendar.badge.clock" : "calendar")
                }
                .tag(2)

            ResourcesView()
                .tabItem {
                    Label("Resources", systemImage: selectedTab == 3 ? "folder.fill" : "folder")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: selectedTab == 4 ? "person.fill" : "person")
                }
                .tag(4)
        }
        .accentColor(FBLAColors.goldAccent)
        .onChange(of: selectedTab) {
            FBLAHaptics.selection()
        }
    }
}
