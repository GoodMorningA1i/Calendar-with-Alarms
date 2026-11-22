//
//  ContentView.swift
//  Calendar-with-Alarms
//
//  Created by Ali Syed on 2026-11-21.
//

import AlarmKit
import SwiftUI

struct AlarmMetadata_: AlarmMetadata {}   // required generic; can carry custom data

struct ContentView: View {
    @State private var status = ""

    var body: some View {
        VStack(spacing: 16) {
            Button("Set Alarm in 10 Seconds") {
                Task { await scheduleAlarm() }
            }
            .buttonStyle(.borderedProminent)

            Text(status)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private func scheduleAlarm() async {
        let manager = AlarmManager.shared

        do {
            // 1. Authorization
            switch manager.authorizationState {
            case .notDetermined:
                guard try await manager.requestAuthorization() == .authorized else {
                    status = "Alarm permission denied"
                    return
                }
            case .denied:
                status = "Alarm permission denied. Enable it in Settings."
                return
            default:
                break
            }

            // 2. Fire 10 seconds from now
            let fireDate = Date().addingTimeInterval(10)
            let schedule = Alarm.Schedule.fixed(fireDate)

            // 3. Alert UI
            let alert = AlarmPresentation.Alert(title: "Time's up!")
            let attributes = AlarmAttributes<AlarmMetadata_>(
                presentation: AlarmPresentation(alert: alert),
                tintColor: .blue
            )

            // 4. Schedule it
            let configuration = AlarmManager.AlarmConfiguration.alarm(
                schedule: schedule,
                attributes: attributes
            )
            _ = try await manager.schedule(id: UUID(), configuration: configuration)

            status = "Alarm set for \(fireDate.formatted(date: .omitted, time: .standard))"
        } catch {
            status = "Failed: \(error.localizedDescription)"
        }
    }
}
