//
//  NotificationSettingsView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI
import AVFoundation

struct NotificationSettingsView: View {
    @AppStorage(SettingConstants.isSendingMovementNotifications) private var isSendingMovementNotifications = true
    @AppStorage(SettingConstants.isSendingScreenLockNotifications) private var isSendingScreenLockNotifications = true
    @AppStorage(SettingConstants.isSendingExternalDisplayNotifications) private var isSendingExternalDisplayNotifications = true
    @AppStorage(SettingConstants.notificationSoundPath) private var notificationSoundPath = NotificationConstants.defaultFilePath
    @AppStorage(SettingConstants.isUsingCustomSitNotificationMessage) private var isUsingCustomSitNotificationMessage = false
    @AppStorage(SettingConstants.customSitNotificationMessage) private var customSitNotificationMessage = ""
    @AppStorage(SettingConstants.isUsingCustomStandNotificationMessage) private var isUsingCustomStandNotificationMessage = false
    @AppStorage(SettingConstants.customStandNotificationMessage) private var customStandNotificationMessage = ""

    @State private var audioPlayer: AVAudioPlayer?

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .trailing) {
                Text("Be notified")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Screen lock")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("External display")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Custom tone")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Custom sit message")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Custom stand message")
                    .frame(height: SettingViewConstants.frameHeight)
            }
            VStack(alignment: .leading) {
                Toggle("Send notifications to sit / stand", isOn: $isSendingMovementNotifications)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Send pause / unpause notifications", isOn: $isSendingScreenLockNotifications)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Send pause / unpause notifications", isOn: $isSendingExternalDisplayNotifications)
                    .frame(height: SettingViewConstants.frameHeight)

                HStack {
                    Picker("Select a file", selection: $notificationSoundPath) {
                        Text("Default").tag(NotificationConstants.defaultFilePath)

                        Divider()

                        Text("Basso").tag("Basso.aiff")
                        Text("Blow").tag("Blow.aiff")
                        Text("Bottle").tag("Bottle.aiff")
                        Text("Frog").tag("Frog.aiff")
                        Text("Funk").tag("Funk.aiff")
                        Text("Glass").tag("Glass.aiff")
                        Text("Hero").tag("Hero.aiff")
                        Text("Morse").tag("Morse.aiff")
                        Text("Ping").tag("Ping.aiff")
                        Text("Pop").tag("Pop.aiff")
                        Text("Purr").tag("Purr.aiff")
                        Text("Sosumi").tag("Sosumi.aiff")
                        Text("Submarine").tag("Submarine.aiff")
                        Text("Tink").tag("Tink.aiff")
                    }
                    .labelsHidden()
                    .frame(width: 150, height: SettingViewConstants.frameHeight)

                    Button {
                        guard let soundUrl = Bundle.main.url(forResource: notificationSoundPath, withExtension: nil) else {
                            return print("Audio file not found")
                        }

                        do {
                            audioPlayer = try AVAudioPlayer(contentsOf: soundUrl)

                            audioPlayer?.play()
                        } catch {
                            print("Error playing audio: \(error.localizedDescription)")
                        }
                    } label: {
                        Image(systemName: "play.circle")
                    }
                    .buttonStyle(.plain)
                    .disabled(notificationSoundPath == NotificationConstants.defaultFilePath)
                    .frame(height: SettingViewConstants.frameHeight)
                }

                customMessageField(
                    title: "Use custom sit message",
                    text: $customSitNotificationMessage,
                    isEnabled: $isUsingCustomSitNotificationMessage,
                    placeholder: "Enter a sit notification message"
                )

                customMessageField(
                    title: "Use custom stand message",
                    text: $customStandNotificationMessage,
                    isEnabled: $isUsingCustomStandNotificationMessage,
                    placeholder: "Enter a stand notification message"
                )
            }
        }
    }

    @ViewBuilder
    private func customMessageField(title: String, text: Binding<String>, isEnabled: Binding<Bool>, placeholder: String) -> some View {
        HStack(spacing: 10) {
            Toggle(title, isOn: isEnabled)
                .labelsHidden()
                .frame(height: SettingViewConstants.frameHeight)

            TextField(placeholder, text: text, axis: .horizontal)
                .textFieldStyle(.roundedBorder)
                .frame(width: 240, height: SettingViewConstants.frameHeight)
                .disabled(!isEnabled.wrappedValue)
        }
    }
}

struct NotificationSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NotificationSettingsView()
    }
}
