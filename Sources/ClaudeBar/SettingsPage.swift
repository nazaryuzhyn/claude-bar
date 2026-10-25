import AppKit
import ClaudeBarCore
import SwiftUI

struct SettingsPage: View {
    @Bindable var model: AppModel
    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(model.texts.settings)
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Button(model.texts.done, action: close)
                    .buttonStyle(ActionButtonStyle())
            }

            Divider()

            row(model.texts.sound) {
                Toggle(model.texts.sound, isOn: $model.soundsEnabled).labelsHidden()
            }
            row(model.texts.banners, info: model.texts.bannersNote) {
                Toggle(model.texts.banners, isOn: $model.bannersEnabled).labelsHidden()
            }
            if model.bannersEnabled, model.notifier.permission == .denied {
                Text(model.texts.bannersDenied)
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.signal)
                Button(model.texts.openSystemSettings) {
                    let id = Bundle.main.bundleIdentifier ?? ""
                    if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension?id=\(id)") {
                        NSWorkspace.shared.open(url)
                    }
                }
                .buttonStyle(ActionButtonStyle())
            }
            row(model.texts.jumpToSessions, info: model.texts.jumpToSessionsNote) {
                Toggle(model.texts.jumpToSessions, isOn: $model.jumpsToSessions).labelsHidden()
            }

            Divider()

            row(model.texts.thresholdSetting(model.threshold)) {
                Stepper("", value: $model.threshold, in: 50...100, step: 5).labelsHidden()
            }
            if model.statusLineLooksMissing {
                row(model.texts.limitsSetting, info: model.texts.showLimitsNote) {
                    if !model.statusLineRequested {
                        Button(model.texts.showLimits) { model.requestStatusLine() }
                            .buttonStyle(ActionButtonStyle())
                    }
                }
                if model.statusLineRequested {
                    Text(model.texts.statusLinePending)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            row(model.texts.privateMode, info: model.texts.privateModeNote) {
                Toggle(model.texts.privateMode, isOn: $model.privateMode).labelsHidden()
            }

            Divider()

            row(model.texts.languageSetting) {
                Picker(model.texts.languageSetting, selection: $model.language) {
                    ForEach(Language.allCases) { language in
                        Text(language.name).tag(language)
                    }
                }
                .labelsHidden()
                .fixedSize()
            }
            row(model.texts.launchAtLogin) {
                Toggle(model.texts.launchAtLogin, isOn: Binding(
                    get: { model.launchAtLogin },
                    set: { model.setLaunchAtLogin($0) }
                ))
                .labelsHidden()
            }
            if let detail = model.loginErrorDetail {
                Text(model.texts.loginError(detail))
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.over)
            }

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                Text(model.texts.lastHookEvent(model.lastEventAt, now: model.now))
                Text(model.texts.limitsUpdated(model.lastObservedAt, now: model.now))
            }
            .font(.system(size: 11))
            .foregroundStyle(.secondary)

            Button(model.texts.testNotice) { model.sendTest() }
                .buttonStyle(ActionButtonStyle())
        }
        .toggleStyle(.switch)
        .controlSize(.small)
        .padding(14)
    }

    /// Label on the left, control on the right, so every control lines up in one column. An
    /// explanation stays behind an info button instead of a paragraph under the row.
    private func row(_ label: String, info: String? = nil, @ViewBuilder control: () -> some View) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 13))
            if let info {
                InfoButton(text: info)
            }
            Spacer(minLength: 12)
            control()
        }
    }
}

/// Shows its text as a tooltip on hover and in a popover on click.
struct InfoButton: View {
    let text: String
    @StateObject private var popover = Flag()

    var body: some View {
        Button { popover.isOn.toggle() } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .pointingHand()
        .help(text)
        .accessibilityLabel(text)
        .popover(isPresented: $popover.isOn, arrowEdge: .bottom) {
            Text(text)
                .font(.system(size: 12))
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 240, alignment: .leading)
                .padding(12)
        }
    }
}
