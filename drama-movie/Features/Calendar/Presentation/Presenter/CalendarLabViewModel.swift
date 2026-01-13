//
//  CalendarLabViewModel.swift
//  drama-movie
//
//  Created by Codex on 2026-01-05.
//

import SwiftUI
import EventKit
import EventKitUI
import Combine

class CalendarLabViewModel: ObservableObject {
    private let calendarService: CalendarAccessServicing

    @Published var authorizationStatus: EKAuthorizationStatus
    @Published var calendars: [EKCalendar] = []
    @Published var statusMessage: String = "Waiting to request access."
    @Published var events: [EKEvent] = []
    @Published var editorContext: EventEditorContext?
    @Published var currentMonthStart: Date

    init(calendarService: CalendarAccessServicing = CalendarAccessService()) {
        self.calendarService = calendarService
        self.authorizationStatus = calendarService.currentAuthorizationStatus()
        self.currentMonthStart = CalendarLabViewModel.startOfMonth(for: Date())
    }

    private static func startOfMonth(for date: Date) -> Date {
        let calendar = Calendar.current
        return calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }

    var authorizationLabel: String {
        if #available(iOS 17.0, macOS 14.0, *) {
            switch authorizationStatus {
            case .notDetermined:
                return "Not requested"
            case .restricted:
                return "Restricted"
            case .denied:
                return "Denied"
            case .fullAccess:
                return "Full access"
            case .writeOnly:
                return "Write-only"
            @unknown default:
                return "Unknown"
            }
        } else {
            switch authorizationStatus {
            case .notDetermined:
                return "Not requested"
            case .restricted:
                return "Restricted"
            case .denied:
                return "Denied"
            case .fullAccess:
                return "Full Access"
            case .writeOnly:
                return "Write only"
            @unknown default:
                return "Authorized"
            }
        }
    }

    var authorizationColor: Color {
        if #available(iOS 17.0, macOS 14.0, *) {
            switch authorizationStatus {
            case .fullAccess:
                return Color.green.opacity(0.8)
            case .writeOnly:
                return Color.blue.opacity(0.8)
            case .restricted, .denied:
                return Color.red.opacity(0.8)
            default:
                return Color.orange.opacity(0.8)
            }
        } else {
            switch authorizationStatus {
            case .restricted, .denied:
                return Color.red.opacity(0.8)
            case .notDetermined:
                return Color.orange.opacity(0.8)
            default:
                return Color.green.opacity(0.8)
            }
        }
    }

    var canRead: Bool {
        if #available(iOS 17.0, macOS 14.0, *) {
            return authorizationStatus == .fullAccess
        } else {
            switch authorizationStatus {
            case .restricted, .denied, .notDetermined:
                return false
            default:
                return true
            }
        }
    }

    var canWrite: Bool {
        if #available(iOS 17.0, macOS 14.0, *) {
            return authorizationStatus == .fullAccess || authorizationStatus == .writeOnly
        } else {
            switch authorizationStatus {
            case .restricted, .denied, .notDetermined:
                return false
            default:
                return true
            }
        }
    }

    func bootstrap() {
        authorizationStatus = calendarService.currentAuthorizationStatus()
        if canRead {
            loadCalendars()
            loadEvents()
        }
    }

    func requestAccess() {
        calendarService.requestAccess { [weak self] granted, error in
            DispatchQueue.main.async {
                guard let self else { return }
                self.authorizationStatus = self.calendarService.currentAuthorizationStatus()

                if let error {
                    self.statusMessage = "Error: \(error.localizedDescription)"
                } else if granted {
                    self.statusMessage = "Access granted. Calendars refreshed."
                    self.loadCalendars()
                    self.loadEvents()
                } else {
                    self.statusMessage = "Access denied. Update permissions in Settings."
                    self.calendars = []
                    self.events = []
                }
            }
        }
    }

    func loadCalendars() {
        guard canRead else {
            statusMessage = "Permission needed to read calendars."
            calendars = []
            return
        }

        calendars = calendarService.calendars()
        statusMessage = calendars.isEmpty ? "No calendars available." : "Calendars loaded."
    }

    func loadEvents() {
        guard canRead else {
            statusMessage = "Permission needed to read events."
            events = []
            return
        }

        let calendar = Calendar.current
        let start = currentMonthStart
        let end = calendar.date(byAdding: .month, value: 1, to: start) ?? start
        events = calendarService.events(startDate: start, endDate: end)
        statusMessage = events.isEmpty ? "No events found for \(monthTitle)." : "Events loaded."
    }

    func prepareAppleEditor() -> Bool {
        guard canWrite else {
            statusMessage = "Needs write permission to create events."
            return false
        }

        let defaultCalendar = calendarService.defaultWritableCalendar(in: calendars)
        editorContext = calendarService.newEventContext(defaultCalendar: defaultCalendar)
        return true
    }

    func handleEditorCompletion(action: EKEventEditViewAction) {
        switch action {
        case .saved:
            statusMessage = "Event saved with Apple UI."
            loadEvents()
        case .canceled:
            statusMessage = "Event editor canceled."
        case .deleted:
            statusMessage = "Event deleted."
            loadEvents()
        @unknown default:
            statusMessage = "Event editor finished."
        }
    }

    func shiftMonth(by value: Int) {
        let calendar = Calendar.current
        currentMonthStart = calendar.date(byAdding: .month, value: value, to: currentMonthStart) ?? currentMonthStart
        loadEvents()
    }

    var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: currentMonthStart)
    }

    func color(for calendar: EKCalendar) -> Color {
        Color(cgColor: calendar.cgColor)
    }

    func sourceLabel(for calendar: EKCalendar) -> String {
        calendar.source.title
    }
}
