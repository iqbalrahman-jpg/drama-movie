//
//  CalendarLabView.swift
//  drama-movie
//
//  Created by Codex on 2026-01-04.
//

import SwiftUI
import EventKit

struct CalendarLabView: View {
    @StateObject private var viewModel = CalendarLabViewModel()
    @State private var isShowingAppleEditor = false
    @State private var isShowingEventViewer = false
    @State private var selectedEvent: EKEvent?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.97, blue: 1.0),
                    Color(red: 0.91, green: 0.95, blue: 0.96),
                    Color(red: 0.97, green: 0.93, blue: 0.96)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                header
                capabilityGrid
                statusCard
                actionsCard
                eventsCard
                calendarsCard
            }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
        }
        .onAppear {
            viewModel.bootstrap()
        }
        #if os(iOS)
        .sheet(isPresented: $isShowingAppleEditor) {
            editorSheet
        }
        .sheet(isPresented: $isShowingEventViewer) {
            eventViewerSheet
        }
        #endif
    }
}

private extension CalendarLabView {
    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Calendar Lab")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.black.opacity(0.9))

            Text("Experiment with EventKit: explore calendars, request access, add via Apple UI, and browse upcoming events without leaving the app.")
                .font(.callout)
                .foregroundStyle(Color.black.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var capabilityGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What you can do")
                .font(.title3.bold())
                .foregroundStyle(Color.black.opacity(0.8))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Capability.allCases, id: \.self) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: item.icon)
                                .foregroundStyle(Color.white)
                                .padding(10)
                                .background(
                                    Circle()
                                        .fill(item.tint.opacity(0.9))
                                )
                            Spacer()
                        }

                        Text(item.title)
                            .font(.headline)
                            .foregroundStyle(Color.black.opacity(0.9))

                        Text(item.subtitle)
                            .font(.footnote)
                            .foregroundStyle(Color.black.opacity(0.6))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white.opacity(0.9))
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 12)
                }
            }
        }
    }

    var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Access status", systemImage: "lock.shield")
                    .font(.headline)
                    .foregroundStyle(Color.black.opacity(0.85))
                Spacer()
                Text(viewModel.authorizationLabel)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(viewModel.authorizationColor)
                    )
                    .shadow(color: viewModel.authorizationColor.opacity(0.25), radius: 12, x: 0, y: 8)
            }

            VStack(alignment: .leading, spacing: 6) {
                Label(viewModel.statusMessage, systemImage: "info.circle")
                    .foregroundStyle(Color.black.opacity(0.7))
                    .font(.subheadline)

                HStack(spacing: 10) {
                    Pill(text: viewModel.canRead ? "Can read" : "Read blocked", icon: viewModel.canRead ? "eye" : "eye.slash", tint: viewModel.canRead ? .green : .orange)
                    Pill(text: viewModel.canWrite ? "Can write" : "Write blocked", icon: viewModel.canWrite ? "pencil" : "pencil.slash", tint: viewModel.canWrite ? .blue : .orange)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.92))
        )
        .shadow(color: Color.black.opacity(0.1), radius: 22, x: 0, y: 14)
    }

    var actionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick actions")
                .font(.title3.bold())
                .foregroundStyle(Color.black.opacity(0.8))

            Text("Use these to try EventKit flows without leaving the page.")
                .font(.footnote)
                .foregroundStyle(Color.black.opacity(0.65))

            VStack(spacing: 10) {
                actionButton(title: "Request calendar permission", subtitle: "Ask once, then reload calendars", icon: "hand.raised") {
                    viewModel.requestAccess()
                }

                actionButton(title: "Refresh calendars", subtitle: "Pull iCloud / Google / local lists", icon: "arrow.clockwise") {
                    viewModel.loadCalendars()
                    viewModel.loadEvents()
                }

                actionButton(title: "Refresh events", subtitle: "Load this month", icon: "calendar") {
                    viewModel.loadEvents()
                }

                #if os(iOS)
                actionButton(title: "Add with Apple UI", subtitle: "Use the native event editor", icon: "calendar.badge.plus") {
                    if viewModel.prepareAppleEditor() {
                        isShowingAppleEditor = true
                    }
                }
                #endif
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.94))
        )
        .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 12)
    }

    var calendarsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Calendars in scope")
                    .font(.title3.bold())
                    .foregroundStyle(Color.black.opacity(0.8))
                Spacer()
                Text("\(viewModel.calendars.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.purple.opacity(0.65))
                    )
                    .shadow(color: Color.purple.opacity(0.2), radius: 12, x: 0, y: 8)
            }

            if viewModel.calendars.isEmpty {
                Text("No calendars yet. Request access, then tap refresh.")
                    .font(.subheadline)
                    .foregroundStyle(Color.black.opacity(0.6))
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.calendars, id: \.calendarIdentifier) { calendar in
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(viewModel.color(for: calendar))
                                .frame(width: 10)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(calendar.title)
                                    .font(.headline)
                                    .foregroundStyle(Color.black.opacity(0.9))

                                Text("\(viewModel.sourceLabel(for: calendar)) • \(calendar.allowsContentModifications ? "Writable" : "Read-only")")
                                    .font(.footnote)
                                    .foregroundStyle(Color.black.opacity(0.6))
                            }

                            Spacer()
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.95))
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 10)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.9))
        )
        .shadow(color: Color.black.opacity(0.08), radius: 22, x: 0, y: 12)
    }

    var eventsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(viewModel.monthTitle)
                    .font(.title3.bold())
                    .foregroundStyle(Color.black.opacity(0.8))

                Spacer()

                HStack(spacing: 10) {
                    Button {
                        viewModel.shiftMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(Color.black.opacity(0.7))
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.85))
                            )
                            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 8)
                    }
                    .buttonStyle(.plain)

                    Button {
                        viewModel.shiftMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color.black.opacity(0.7))
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.85))
                            )
                            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 8)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    viewModel.loadEvents()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundStyle(Color.black.opacity(0.7))
                        .padding(8)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.85))
                        )
                        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 8)
                }
                .buttonStyle(.plain)
            }

            if viewModel.events.isEmpty {
                Text("No events found for \(viewModel.monthTitle). Add with Apple UI or refresh.")
                    .font(.subheadline)
                    .foregroundStyle(Color.black.opacity(0.6))
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.events, id: \.calendarItemIdentifier) { event in
                        #if os(iOS)
                        Button {
                            selectedEvent = event
                            isShowingEventViewer = true
                        } label: {
                            eventRow(event: event)
                        }
                        .buttonStyle(.plain)
                        #else
                        eventRow(event: event)
                        #endif
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.9))
        )
        .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 12)
    }

    func eventRow(event: EKEvent) -> some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(cgColor: event.calendar.cgColor))
                .frame(width: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(event.title.isEmpty ? "Untitled event" : event.title)
                    .font(.headline)
                    .foregroundStyle(Color.black.opacity(0.9))

                Text(eventTimeText(event))
                    .font(.footnote)
                    .foregroundStyle(Color.black.opacity(0.7))

                Text(event.calendar.title)
                    .font(.caption)
                    .foregroundStyle(Color.black.opacity(0.55))
            }

            Spacer()

            #if os(iOS)
            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.black.opacity(0.45))
            #endif
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.96))
        )
        .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 10)
    }

    func eventTimeText(_ event: EKEvent) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d • h:mm a"
        let start = event.startDate ?? Date()
        let end = event.endDate ?? start

        if event.isAllDay {
            formatter.dateFormat = "EEE, MMM d (All day)"
            return formatter.string(from: start)
        }

        return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
    }

    func actionButton(title: String, subtitle: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 36, height: 36)
                        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 6)
                    Image(systemName: icon)
                        .foregroundStyle(Color.black.opacity(0.75))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color.black.opacity(0.9))
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(Color.black.opacity(0.6))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.black.opacity(0.45))
                    .font(.subheadline.weight(.semibold))
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.96),
                                Color(red: 0.93, green: 0.96, blue: 1.0).opacity(0.9)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 12)
        }
        .buttonStyle(.plain)
    }
}

#if os(iOS)
private extension CalendarLabView {
    @ViewBuilder
    var editorSheet: some View {
        if let editorContext = viewModel.editorContext {
            EventEditView(
                eventStore: editorContext.eventStore,
                event: editorContext.event
            ) { action in
                isShowingAppleEditor = false
                viewModel.handleEditorCompletion(action: action)
            }
        }
    }

    @ViewBuilder
    var eventViewerSheet: some View {
        if let event = selectedEvent {
            EventDetailView(event: event) {
                isShowingEventViewer = false
                selectedEvent = nil
                viewModel.loadEvents()
            } onClose: {
                isShowingEventViewer = false
                selectedEvent = nil
            }
        }
    }
}
#endif
