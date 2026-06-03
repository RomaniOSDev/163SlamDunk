//
//  AppLink.swift
//  163SlamDunk
//

import Foundation

enum AppLink: String, CaseIterable {
    case privacyPolicy = "https://www.termsfeed.com/live/4c15e0bb-d374-4f18-b342-933884e5b452"
    case termsOfUse = "https://www.termsfeed.com/live/f09730f8-de1b-48f1-940e-7573727cb513"

    var url: URL? {
        URL(string: rawValue)
    }
}
