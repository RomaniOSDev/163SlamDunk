//
//  DateFormatting.swift
//  163SlamDunk
//

import Foundation

private let englishUS = Locale(identifier: "en_US_POSIX")

func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = englishUS
    formatter.dateStyle = .medium
    formatter.timeStyle = .short
    return formatter.string(from: date)
}

func formattedShortDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = englishUS
    formatter.dateFormat = "MM/dd/yyyy"
    return formatter.string(from: date)
}

func formattedTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = englishUS
    formatter.dateFormat = "HH:mm"
    return formatter.string(from: date)
}

func formattedRelativeDay(_ date: Date) -> String {
    let calendar = Calendar.current
    if calendar.isDateInToday(date) { return "Today" }
    if calendar.isDateInYesterday(date) { return "Yesterday" }
    let formatter = RelativeDateTimeFormatter()
    formatter.locale = Locale(identifier: "en_US")
    formatter.unitsStyle = .abbreviated
    return formatter.localizedString(for: date, relativeTo: Date())
}

func formattedSessionListDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = englishUS
    formatter.dateFormat = "MMM d · HH:mm"
    return formatter.string(from: date)
}
