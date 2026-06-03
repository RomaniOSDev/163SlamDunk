//
//  SettingsView.swift
//  163SlamDunk
//

import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        rateApp()
                    } label: {
                        Label("Rate us", systemImage: "star.fill")
                            .foregroundColor(.primary)
                    }

                    Button {
                        openPolicy(.privacyPolicy)
                    } label: {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                            .foregroundColor(.primary)
                    }

                    Button {
                        openPolicy(.termsOfUse)
                    } label: {
                        Label("Terms of Use", systemImage: "doc.text.fill")
                            .foregroundColor(.primary)
                    }
                } header: {
                    Text("Support & legal")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .slamScreenChrome()
        .tint(.slamAccent)
    }

    private func openPolicy(_ link: AppLink) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    SettingsView()
}
