//
//  ContentView.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import SwiftUI

struct ContentView: View {
  @Environment(\.dependencies) private var dependencies
  @State private var selectedTab = 0

  var body: some View {
    TabView(selection: $selectedTab) {
      HomeView(viewModel: dependencies.makeHomeViewModel())
        .tabItem {
          Image(systemName: "house")
          Text("Home")
        }
        .tag(0)

      ProfileView(viewModel: dependencies.makeProfileViewModel(userId: UUID()))
        .tabItem {
          Image(systemName: "person")
          Text("Profile")
        }
        .tag(1)
    }
  }
}

#Preview {
  ContentView()
    .environment(\.dependencies, DependencyContainer.shared)
}
