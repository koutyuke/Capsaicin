import CapsaicinCore
import CapsaicinPlatform
import Foundation

enum SettingsSection: String, CaseIterable, Identifiable {
    case general, sleep, feedback, controls, helper, about

    var id: Self {
        self
    }

    var title: String {
        text("title")
    }

    var symbol: String {
        switch self {
        case .general: "gearshape"
        case .sleep: "moon.zzz"
        case .feedback: "custom.capsaicin.led"
        case .controls: "keyboard"
        case .helper: "lock.shield"
        case .about: "info.circle"
        }
    }

    func text(_ key: String) -> String {
        let table = "Settings" + rawValue.prefix(1).uppercased() + rawValue.dropFirst()
        return Bundle(for: SettingsResources.self).localizedString(forKey: key, value: nil, table: table)
    }
}

private final class SettingsResources: NSObject {}

enum SettingsLidCloseChoice: String, CaseIterable {
    case sleep, turnOff, zeroBrightness, keepOn

    init(settings: Settings) {
        guard settings.blocksManualSleep else { self = .sleep; return }
        switch settings.lidCloseDisplay {
        case .turnOff: self = .turnOff
        case .zeroBrightness: self = .zeroBrightness
        case .keepOn: self = .keepOn
        }
    }
}

struct SettingsSleepRow: Identifiable {
    let key: String
    let symbol: String?
    let setting: WritableKeyPath<Settings, Bool>?
    let state: SleepSettingRowState
    var help = ""
    /// 注意の文。説明文の先頭とメニューの副題で使う。
    var warning = ""
    /// 保存値と逆の意味の項目名を持つ。スイッチのオンは保存値の false に当たる。
    var inverted = false
    var warningLabel = ""
    var needsHelperInstallation = false
    var id: String {
        key
    }

    var isOn: Bool {
        switch state {
        case let .editable(value): value != inverted
        case .onWithoutHelper: true
        }
    }

    var isToggleEnabled: Bool {
        !needsHelperInstallation || isOn
    }

    func canSelect(_ choice: SettingsLidCloseChoice) -> Bool {
        choice == .sleep || !needsHelperInstallation
    }

    static func rows(settings: Settings, capabilities: MachineCapabilities,
                     helper: HelperInstallationState, brightnessUnavailable: Bool) -> [Self]
    {
        let presentation = SleepSettingsPresentation(settings: settings, isHelperInstalled: helper == .installed)
        let manual = capabilities.hasLid ? "lidClose" : "manual"
        let definitions: [Self] = [
            Self(key: "display", symbol: "display", setting: \.blocksDisplaySleep, state: presentation.displaySleep,
                 inverted: true),
            Self(key: manual, symbol: capabilities.hasLid ? "laptopcomputer" : "powersleep",
                 setting: capabilities.hasLid ? nil : \.blocksManualSleep, state: presentation.manualSleep,
                 needsHelperInstallation: helper != .installed),
        ]
        return definitions.map { row in
            var row = row
            var warnings: [String] = []
            if row.state == .onWithoutHelper {
                warnings.append(helper == .administratorsOnly ? "helperAdministratorsOnly" : "helperInactive")
            }
            if row.key == "lidClose", SettingsLidCloseChoice(settings: settings) == .zeroBrightness,
               brightnessUnavailable
            {
                warnings.append("brightnessUnavailable")
            }
            row.warningLabel = warnings.map { SettingsSection.sleep.text($0 + ".a11y") }.formatted(.list(type: .and))
            let warningTexts = warnings.map { SettingsSection.sleep.text($0) }
            row.warning = warningTexts.joined(separator: "\n")
            var help = warningTexts
            // 選んでいる値のことと読まれないよう、ヘルパーが要る選択肢を名指しして、選べるようにする条件を書く。
            if row.needsHelperInstallation, !row.isOn {
                let condition = helper == .administratorsOnly ? ".administratorRequired" : ".helperRequired"
                help.append(SettingsSection.sleep.text(row.key + condition))
            }
            // 「ディスプレイを閉じたとき」は、項目名と選択肢で足りるので固定の説明文は置かない。
            if row.key != "lidClose" {
                help.append(SettingsSection.sleep.text(row.key + ".help"))
            }
            row.help = help.joined(separator: "\n")
            return row
        }
    }
}

struct SettingsReleasePresentation {
    let timerEnabled: Bool
    let timeEnabled: Bool
    let showsBattery: Bool
    let batteryEnabled: Bool
    init(settings: Settings, capabilities: MachineCapabilities) {
        timerEnabled = settings.timerEnabled
        timeEnabled = settings.specifiedTimeEnabled
        showsBattery = capabilities.hasInternalBattery
        batteryEnabled = settings.batteryConditionEnabled
    }
}
