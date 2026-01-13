//
//  CalendarAccessService.swift
//  drama-movie
//
//  Created by Codex on 2026-01-05.
//

import EventKit

struct EventEditorContext {
    let eventStore: EKEventStore
    let event: EKEvent
}

protocol CalendarAccessServicing {
    func currentAuthorizationStatus() -> EKAuthorizationStatus
    func requestAccess(completion: @escaping (Bool, Error?) -> Void)
    func calendars() -> [EKCalendar]
    func defaultWritableCalendar(in calendars: [EKCalendar]) -> EKCalendar?
    func events(startDate: Date, endDate: Date) -> [EKEvent]
    func newEventContext(defaultCalendar: EKCalendar?) -> EventEditorContext
}

final class CalendarAccessService: CalendarAccessServicing {
    private let eventStore: EKEventStore

    init(eventStore: EKEventStore = EKEventStore()) {
        self.eventStore = eventStore
    }

    func currentAuthorizationStatus() -> EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    func requestAccess(completion: @escaping (Bool, Error?) -> Void) {
        eventStore.requestAccess(to: .event, completion: completion)
    }

    func calendars() -> [EKCalendar] {
        let allCalendars = eventStore.calendars(for: .event)
        return allCalendars.sorted { lhs, rhs in
            lhs.source.title.localizedCaseInsensitiveCompare(rhs.source.title) == .orderedAscending
        }
    }

    func defaultWritableCalendar(in calendars: [EKCalendar]) -> EKCalendar? {
        if let defaultCalendar = eventStore.defaultCalendarForNewEvents, defaultCalendar.allowsContentModifications {
            return defaultCalendar
        }

        return calendars.first { $0.allowsContentModifications }
            ?? eventStore.calendars(for: .event).first { $0.allowsContentModifications }
    }

    func events(startDate: Date, endDate: Date) -> [EKEvent] {
        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
        let matched = eventStore.events(matching: predicate)
        return matched.sorted { lhs, rhs in
            lhs.startDate < rhs.startDate
        }
    }

    func newEventContext(defaultCalendar: EKCalendar?) -> EventEditorContext {
        let event = EKEvent(eventStore: eventStore)
        event.calendar = defaultCalendar ?? eventStore.defaultCalendarForNewEvents
        return EventEditorContext(eventStore: eventStore, event: event)
    }
}
