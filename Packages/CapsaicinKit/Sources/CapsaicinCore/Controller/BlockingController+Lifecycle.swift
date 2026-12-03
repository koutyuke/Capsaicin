public extension BlockingController {
    func restoreBrightnessAtLaunch() {
        notifyingWarnings {
            guard let record = ports.brightnessRecords.load() else { return }
            savedBrightness = record.savedBrightness
            if savedBrightness == nil {
                removeBrightnessRecord()
            } else {
                restoreBrightness(onlyIfZero: true)
            }
        }
    }

    /// 輝度の復元と、ヘルパーの登録し直しの後に呼ぶ。
    func finishLaunching() {
        notifyingWarnings { alignStopped() }
    }

    /// 終了の種類によらず後片付けする。HUD は出さない。
    func terminate() {
        notifyingWarnings { restoreStopped() }
    }

    func helperConnectionLost(_: HelperConnectionLoss) {
        observed[.systemSleepDisabled] = false
        let targets = currentTargets
        guard targets.contains(.systemSleepDisabled) else { return }
        notifyingWarnings {
            if ports.helper.isHelperInstalled {
                align([.systemSleepDisabled], to: targets)
            }
            // 再送を待つ間に登録や許可が外されることもある。
            if !ports.helper.isHelperInstalled {
                observed[.systemSleepDisabled] = false
                release(ports.helper.isHelperAwaitingApproval ? .helperApprovalRevoked : .helperUnregistered)
                return
            }
            reevaluateMisalignments(targets: targets)
        }
    }

    func prepareHelperRemoval() -> Bool {
        notifyingWarnings {
            align([.systemSleepDisabled], to: [])
            reevaluateMisalignments(targets: currentTargets)
            // off に失敗しても登録解除を続け、デーモンの終了時の後片付けに任せる。
            return true
        }
    }

    /// アプリは、この後の `settings` を保存する。
    func helperRemovalSucceeded() {
        notifyingWarnings {
            ports.helper.closeConnection()
            observed[.systemSleepDisabled] = false
            var newSettings = settings
            newSettings.blocksManualSleep = false
            _ = applySettings(newSettings)
            reevaluateMisalignments(targets: currentTargets)
        }
    }

    func helperRemovalFailed() {
        notifyingWarnings { reevaluateMisalignments(targets: currentTargets) }
    }
}
