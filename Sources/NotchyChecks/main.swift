import Foundation

// Add one line per checks file.
runHookModelChecks()
runSessionStoreChecks()
runApprovalQueueChecks()
runSettingsInstallerChecks()
runHookServerChecks()
runPanelSizeChecks()
runArmingGateChecks()
runNotchStyleChecks()
runNowPlayingChecks()
runTabCopyChecks()
runLineSplitterChecks()
runMediaKeyChecks()
runSettingsModelChecks()
runTabDragChecks()
runBannerChecks()
runDeviceEventChecks()
runAlertStoreChecks()
runNotificationWalkChecks()
runCalendarChecks()
runClaudeFinishedChecks()
runMicCallChecks()
runTabSplitChecks()
runClickThroughChecks()
runContentGateResetChecks()
runMotionChecks()
runWelcomeChecks()
runReopenPolicyChecks()
runShelfChecks()

// Leave nothing behind: emptied test suites still keep a plist, and URLSession makes cache folders.
let lib = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
for suite in ["notchy-checks-panelsize", "notchy-checks-panelsize-auto"] {
    CFPreferencesAppSynchronize(suite as CFString)
    try? FileManager.default.removeItem(at: lib.appendingPathComponent("Preferences/\(suite).plist"))
}
URLSession.shared.invalidateAndCancel()
for dir in ["Caches/NotchyChecks", "HTTPStorages/NotchyChecks"] {
    try? FileManager.default.removeItem(at: lib.appendingPathComponent(dir))
}

print("PASS \(checkPassed) / FAIL \(checkFailures.count)")
for name in checkFailures { print("FAILED: \(name)") }
exit(checkFailures.isEmpty ? 0 : 1)
