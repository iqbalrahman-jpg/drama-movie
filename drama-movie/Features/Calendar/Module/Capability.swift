//
//  Capability.swift
//  drama-movie
//
//  Created by Iqbal Rahman on 2026-01-13.
//

import SwiftUI

enum Capability: CaseIterable {
    case read
    case write
    case recurrence
    case alerts
    case attendees
    case uiHelpers

    var title: String {
        switch self {
        case .read: return "Read calendars"
        case .write: return "Write & copy"
        case .recurrence: return "Repeat rules"
        case .alerts: return "Alerts & travel"
        case .attendees: return "Attendees"
        case .uiHelpers: return "Apple UI"
        }
    }

    var subtitle: String {
        switch self {
        case .read:
            return "List iCloud/Google calendars, filter by source, fetch date ranges."
        case .write:
            return "Create, update, duplicate events into Google, iCloud, or local calendars."
        case .recurrence:
            return "Build daily/weekly/monthly patterns, exceptions, and detaching single edits."
        case .alerts:
            return "Add relative/absolute alerts, travel time, and availability (busy/free)."
        case .attendees:
            return "Add invitees, set roles and statuses, and check response updates."
        case .uiHelpers:
            return "Present EKEventView/Edit or EKCalendarChooser instead of custom UI."
        }
    }

    var icon: String {
        switch self {
        case .read: return "eye"
        case .write: return "square.and.pencil"
        case .recurrence: return "repeat"
        case .alerts: return "alarm"
        case .attendees: return "person.2"
        case .uiHelpers: return "sparkles"
        }
    }

    var tint: Color {
        switch self {
        case .read: return Color.blue
        case .write: return Color.green
        case .recurrence: return Color.purple
        case .alerts: return Color.orange
        case .attendees: return Color.red
        case .uiHelpers: return Color.cyan
        }
    }
}
