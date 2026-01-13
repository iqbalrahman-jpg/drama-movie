//
//  EventDetailView.swift
//  drama-movie
//
//  Created by Codex on 2026-01-05.
//

import SwiftUI
import EventKit
import EventKitUI
import UIKit

#if os(iOS)
struct EventDetailView: UIViewControllerRepresentable {
    let event: EKEvent
    let onComplete: () -> Void
    let onClose: () -> Void

    func makeUIViewController(context: Context) -> UINavigationController {
        let controller = EKEventViewController()
        controller.event = event
        controller.allowsEditing = true
        controller.allowsCalendarPreview = true
        controller.delegate = context.coordinator

        controller.navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: context.coordinator,
            action: #selector(Coordinator.didTapClose)
        )

        return UINavigationController(rootViewController: controller)
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(onComplete: onComplete, onClose: onClose)
    }

    final class Coordinator: NSObject, EKEventViewDelegate {
        let onComplete: () -> Void
        let onClose: () -> Void

        init(onComplete: @escaping () -> Void, onClose: @escaping () -> Void) {
            self.onComplete = onComplete
            self.onClose = onClose
        }

        func eventViewController(_ controller: EKEventViewController, didCompleteWith action: EKEventViewAction) {
            controller.dismiss(animated: true, completion: onComplete)
        }

        @objc
        func didTapClose() {
            onClose()
        }
    }
}
#endif
