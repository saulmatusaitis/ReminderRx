//
//  ReminderRxApp.swift
//  ReminderRx
//
//  Created by ECC Student #5 on 7/2/25.
//

import SwiftUI
import UserNotifications


@main
struct ReminderRxApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: varStore(),
                        medModel: medicationModel())
        }
    }
}


func requestNotificationPermission() {
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
        if granted {
            print("✅ Notification permission granted")
        } else {
            print("❌ Notification permission denied: \(error?.localizedDescription ?? "unknown error")")
        }
    }
}
