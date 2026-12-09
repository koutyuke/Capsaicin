import AppKit
import CapsaicinCore
import CapsaicinPlatform
import SwiftUI

struct SettingsView: View {
    @Bindable var model: SettingsModel
    let hotkey: HotkeyController
    @Bindable var selection: SettingsSelection
    let quit: () -> Void
    var bundle: Bundle = .main
    @State private var sidebarHeight: CGFloat = 0
    @State private var editingBatteryPercent: Double?

    var body: some View {
        NavigationSplitView {
            List(
                selection: Binding<SettingsSection?>(
                    get: { selection.section },
                    set: {
                        if let section = $0 {
                            selection.section = section
                        }
                    },
                ),
            ) {
                ForEach(Array(SettingsSection.allCases.prefix(4))) { navigation($0) }
                SettingsSidebarSpacer(availableHeight: sidebarHeight)
                    .listRowInsets(EdgeInsets()).selectionDisabled().accessibilityHidden(true)
                ForEach(Array(SettingsSection.allCases.suffix(2))) { navigation($0) }
            }
            .listStyle(.sidebar)
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.containerSize.height - $0.contentInsets.top - $0.contentInsets.bottom
            } action: { _, height in
                sidebarHeight = height
            }
            .frame(width: 200)
            .navigationSplitViewColumnWidth(200)
            .toolbar(removing: .sidebarToggle)
        } detail: {
            Form {
                switch selection.section {
                case .general: general
                case .sleep: sleep
                case .feedback: feedback
                case .controls: controls
                case .helper: helper
                case .about:
                    SettingsAboutContent(updater: model.app.updater, quit: quit, bundle: bundle)
                }
            }.formStyle(.grouped).toggleStyle(.switch)
                // grouped の Form は上に 20 pt の余白を持つ。システム設定と同じく、見出しの下から 12 pt にする。
                .contentMargins(.top, -8, for: .scrollContent)
                // About の下端はフッターで決めるため、Form 既定の下余白 20 pt を相殺する。
                .contentMargins(.bottom, selection.section == .about ? -20 : 0, for: .scrollContent)
                .navigationTitle(selection.section.title)
                .onChange(of: selection.section, initial: true) {
                    if selection.section == .about {
                        model.app.updater.refresh()
                    }
                }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .background {
            Button("") { NSApp.keyWindow?.performClose(nil) }.keyboardShortcut("w").hidden()
        }
    }

    private func navigation(_ section: SettingsSection) -> some View {
        Label { Text(section.title) } icon: {
            SettingsSidebarIcon(
                image: Image(symbol: section.symbol, bundle: Bundle(for: SettingsWindowController.self)),
            )
        }.tag(section)
    }

    @ViewBuilder
    private var general: some View {
        Section {
            toggle(.general, "launchAtLogin", \.launchesAtLogin, symbol: "power")
        }
        Section {
            toggle(.general, "menuBarIcon", \.showsMenuBarIcon, symbol: "menubar.rectangle")
            toggle(.general, "dockIcon", \.showsDockIcon, symbol: "dock.rectangle")
        }
    }
}

extension SettingsView {
    @ViewBuilder
    private var sleep: some View {
        Section(SettingsSection.sleep.text("behavior.group.title")) {
            ForEach(model.sleepRows.filter { $0.key == "display" }) { sleepRow($0) }
        }
        Section {
            ForEach(model.sleepRows.filter { $0.key != "display" }) { sleepRow($0) }
        }
        release
    }

    private func sleepRow(_ row: SettingsSleepRow) -> some View {
        SettingsRow(
            title: SettingsSection.sleep.text(row.key + ".label"),
            help: row.help, symbol: row.symbol,
            warningLabel: row.warningLabel,
        ) {
            if row.key == "lidClose" {
                Picker(
                    SettingsSection.sleep.text(row.key + ".label"),
                    selection: Binding(get: { model.lidCloseChoice }, set: { choice in
                        Task { await model.changeLidClose(to: choice) }
                    }),
                ) {
                    ForEach(SettingsLidCloseChoice.allCases, id: \.self) { choice in
                        Text(SettingsSection.sleep.text("lidClose." + choice.rawValue)).tag(choice)
                            .selectionDisabled(!row.canSelect(choice))
                    }
                }.labelsHidden().pickerStyle(.menu).disabled(model.isBusy)
            } else if row.setting != nil {
                Toggle(
                    SettingsSection.sleep.text(row.key + ".label"),
                    isOn: Binding(
                        get: { row.isOn }, set: { value in Task { await model.changeSleep(row, to: value) } },
                    ),
                )
                .labelsHidden().disabled(model.isBusy || !row.isToggleEnabled)
            }
        }
    }

    var release: some View {
        let state = SettingsReleasePresentation(
            settings: model.app.settings, capabilities: model.app.capabilities,
        )
        return Group {
            Section(SettingsSection.sleep.text("release.group.title")) {
                toggle(.sleep, "timer", \.timerEnabled, symbol: "timer")
                SettingsRow(
                    title: SettingsSection.sleep.text("timer.duration.label"),
                    child: true, enabled: state.timerEnabled,
                ) {
                    SettingsDurationField(value: binding(\.timerDuration))
                }
            }
            Section {
                toggle(.sleep, "time", \.specifiedTimeEnabled, symbol: "clock", help: true)
                SettingsRow(
                    title: SettingsSection.sleep.text("time.value.label"),
                    child: true, enabled: state.timeEnabled,
                ) {
                    DatePicker(
                        SettingsSection.sleep.text("time.value.label"), selection: timeBinding,
                        displayedComponents: .hourAndMinute,
                    ).labelsHidden().datePickerStyle(.stepperField)
                        .monospacedDigit()
                }
            }
            if state.showsBattery {
                Section(SettingsSection.sleep.text("battery.group.title")) {
                    toggle(
                        .sleep, "battery", \.batteryConditionEnabled, symbol: "battery.50percent",
                    )
                    SettingsRow(
                        title: SettingsSection.sleep.text("battery.threshold.label"),
                        child: true, enabled: state.batteryEnabled,
                    ) {
                        HStack {
                            Text(
                                String(
                                    format: SettingsSection.sleep.text("battery.threshold.value"),
                                    Int(batteryPercent),
                                ),
                            )
                            .monospacedDigit().foregroundStyle(.secondary).fixedSize()
                            Slider(
                                value: Binding(
                                    get: { batteryPercent },
                                    set: { percent in
                                        if editingBatteryPercent != nil {
                                            editingBatteryPercent = percent
                                        } else {
                                            saveBatteryPercent(percent)
                                        }
                                    },
                                ), in: Double(BatteryThreshold.allowedPercents.lowerBound)
                                    ... Double(BatteryThreshold.allowedPercents.upperBound),
                                step: Double(BatteryThreshold.step),
                            ) {
                                Text(SettingsSection.sleep.text("battery.threshold.label"))
                            } tick: {
                                $0.truncatingRemainder(dividingBy: 10) == 0 ? SliderTick($0) : nil
                            } onEditingChanged: { editing in
                                if editing {
                                    editingBatteryPercent = batteryPercent
                                } else if let percent = editingBatteryPercent {
                                    editingBatteryPercent = nil
                                    saveBatteryPercent(percent)
                                }
                            }
                            .labelsHidden().frame(width: 160)
                        }
                    }
                    toggle(
                        .sleep, "battery.ignoreOnAdapter", \.ignoresBatteryOnACPower,
                        child: true, enabled: state.batteryEnabled,
                    )
                }
            }
        }
    }

    private var batteryPercent: Double {
        editingBatteryPercent ?? Double(model.app.settings.batteryThreshold.percent)
    }

    private func saveBatteryPercent(_ percent: Double) {
        if let threshold = BatteryThreshold(percent: Int(percent)) {
            model.change(\.batteryThreshold, to: threshold)
        }
    }

    @ViewBuilder
    private var feedback: some View {
        Section(SettingsSection.feedback.text("led.group.title")) {
            SettingsFeedbackBanner(
                title: SettingsSection.feedback.text("led.description.title"),
                text: SettingsSection.feedback.text("led.description"),
                symbol: "custom.capsaicin.led.fill",
            ) {
                LEDIllustration()
            }
            toggle(.feedback, "led", \.notifiesWithLED, child: true)
        }
        if model.app.hasVirtualKeyboard {
            Section {
                SettingsRow(
                    title: SettingsSection.feedback.text("virtualKeyboard.label"),
                    help: SettingsSection.feedback.text("virtualKeyboard.help"),
                    symbol: "exclamationmark.triangle.fill",
                ) {}
            }
        }
        Section(SettingsSection.feedback.text("hud.group.title")) {
            SettingsFeedbackBanner(
                title: SettingsSection.feedback.text("hud.description.title"),
                text: SettingsSection.feedback.text("hud.description"),
                symbol: "capsule.bottomhalf.filled",
            ) {
                HUDIllustration()
            }
            toggle(.feedback, "hud", \.showsHUD, child: true)
        }
    }

    @ViewBuilder
    private var controls: some View {
        Section(SettingsSection.controls.text("hotkey.group.title")) {
            SettingsRow(
                title: SettingsSection.controls.text("hotkey.label"),
                symbol: "command",
            ) {
                HotkeyRecorder(controller: hotkey)
            }
            if hotkey.hasError {
                Label {
                    Text(SettingsSection.controls.text("hotkey.error.taken"))
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.red)
                }
            }
        }
        Section(SettingsSection.controls.text("cli.group.title")) {
            toggle(.controls, "cli", \.acceptsCLIRequests, symbol: "terminal", help: true)
            SettingsRow(
                title: SettingsSection.controls.text("cli.path.label"),
                symbol: "folder",
            ) {
                let path = bundle.bundleURL.appendingPathComponent("Contents/Helpers/capsaicin").path
                Text(path).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                    .textSelection(.enabled).help(path)
                SettingsCopyButton(path: path)
            }
        }
    }

    @ViewBuilder
    var helper: some View {
        Section {
            SettingsIntroCard(
                title: SettingsSection.helper.text("title"),
                message: SettingsSection.helper.text("intro.message"),
                symbol: "lock.shield",
            )
        }
        Section {
            SettingsRow(
                title: SettingsSection.helper.text("status.label"),
                help: model.helperState == .requiresApproval
                    ? SettingsSection.helper.text("status.requiresApproval.help") : "",
                symbol: "smallcircle.filled.circle",
            ) {
                switch model.helperState {
                case .notInstalled:
                    Text(SettingsSection.helper.text("status.notInstalled")).foregroundStyle(.secondary)
                case .unavailable:
                    Text(SettingsSection.helper.text("status.unavailable")).foregroundStyle(.secondary)
                case .administratorsOnly:
                    Text(SettingsSection.helper.text("status.administratorsOnly")).foregroundStyle(.secondary)
                case .requiresApproval:
                    Label {
                        Text(SettingsSection.helper.text("status.requiresApproval"))
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                    }
                case .installed:
                    Label {
                        Text(SettingsSection.helper.text("status.usable"))
                    } icon: {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    }
                }
            }
            SettingsRow(
                title: SettingsSection.helper.text("manage.label"), symbol: "wrench.and.screwdriver",
            ) {
                switch model.helperState {
                case .notInstalled: helperButton(.install)
                case .requiresApproval:
                    Button(SettingsSection.helper.text("openSystemSettings.button")) {
                        model.openHelperSystemSettings()
                    }.buttonStyle(.bordered).disabled(model.isBusy)
                    helperButton(.remove)
                case .installed: helperButton(.remove)
                case .unavailable, .administratorsOnly: EmptyView()
                }
            }
        }
    }
}

extension SettingsView {
    private func helperButton(_ operation: HelperManagementOperation) -> some View {
        Button(SettingsSection.helper.text(SettingsModel.operationKey(operation) + ".button")) {
            Task { await model.manage(operation) }
        }.buttonStyle(.bordered).disabled(model.isBusy)
    }

    private func toggle(
        _ section: SettingsSection,
        _ key: String,
        _ setting: WritableKeyPath<CapsaicinCore.Settings, Bool>,
        symbol: String? = nil,
        help: Bool = false,
        child: Bool = false,
        enabled: Bool = true,
    ) -> some View {
        SettingsRow(
            title: section.text(key + ".label"), help: help ? section.text(key + ".help") : "",
            symbol: symbol,
            child: child, enabled: enabled,
        ) {
            Toggle(section.text(key + ".label"), isOn: binding(setting)).labelsHidden()
        }
    }

    private func binding<Value>(_ key: WritableKeyPath<CapsaicinCore.Settings, Value>) -> Binding<
        Value,
    > {
        Binding(get: { model.app.settings[keyPath: key] }, set: { model.change(key, to: $0) })
    }

    private var timeBinding: Binding<Date> {
        Binding(
            get: {
                let time = model.app.settings.specifiedTime
                return Calendar.current.date(
                    from: DateComponents(
                        year: 2001,
                        month: 1,
                        day: 1,
                        hour: time.hour,
                        minute: time.minute,
                    ),
                )!
            },
            set: {
                let values = Calendar.current.dateComponents([.hour, .minute], from: $0)
                if let hour = values.hour, let minute = values.minute,
                   let time = TimeOfDay(hour: hour, minute: minute)
                {
                    model.change(\.specifiedTime, to: time)
                }
            },
        )
    }
}
