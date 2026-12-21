import AppKit
import IOKit.pwr_mgt
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let awake = NSMenuItem(title: "Keep Mac Awake", action: #selector(toggleAwake), keyEquivalent: "")
    private let login = NSMenuItem(title: "Open at Login", action: #selector(toggleLogin), keyEquivalent: "")
    private var assertion: IOPMAssertionID?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.autosaveName = "KeepAwake"
        let menu = NSMenu()
        menu.delegate = self
        awake.target = self
        awake.toolTip = "Prevent idle sleep while letting the display turn off."
        login.target = self
        menu.addItem(awake)
        menu.addItem(login)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Keep Awake", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu
        toggleAwake()
    }

    @objc private func toggleAwake() {
        let result: IOReturn
        if let id = assertion {
            result = IOPMAssertionRelease(id)
            if result == kIOReturnSuccess { assertion = nil }
        } else {
            // The same assertion as caffeinate -i. Leave display sleep alone.
            var id: IOPMAssertionID = 0
            result = IOPMAssertionCreateWithName(
                kIOPMAssertPreventUserIdleSystemSleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Keep Awake is preventing idle sleep" as CFString,
                &id
            )
            if result == kIOReturnSuccess { assertion = id }
        }

        let enabled = assertion != nil
        awake.state = enabled ? .on : .off
        let label = enabled ? "Keep Awake is on. The display can sleep." : "Keep Awake is off."
        let symbol = enabled ? "cup.and.saucer.fill" : "cup.and.saucer"
        let button = statusItem.button
        button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        button?.toolTip = label
        button?.setAccessibilityLabel(label)

        if result != kIOReturnSuccess {
            showError("Couldn’t turn Keep Awake \(enabled ? "off" : "on")",
                      detail: "macOS returned error \(result). Try quitting and reopening Keep Awake.")
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        let status = SMAppService.mainApp.status
        login.state = status == .enabled ? .on : .off
        login.title = status == .requiresApproval ? "Allow in Login Items…" : "Open at Login"
    }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled:
                try service.unregister()
            case .requiresApproval:
                SMAppService.openSystemSettingsLoginItems()
            default:
                try service.register()
                if service.status == .requiresApproval {
                    SMAppService.openSystemSettingsLoginItems()
                }
            }
        } catch {
            showError("Couldn’t change Open at Login", detail: error.localizedDescription)
        }
    }

    private func showError(_ title: String, detail: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = detail
        alert.runModal()
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let assertion { IOPMAssertionRelease(assertion) }
    }
}
