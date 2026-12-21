import AppKit
import Foundation

// Inspect only this process. Other apps (including caffeinate) can hold their
// own assertions concurrently and must not affect the result.
func checkSleepMode(enabled: Bool) throws {
    let process = Process()
    let output = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
    process.arguments = ["-g", "assertions"]
    process.standardOutput = output
    try process.run()
    let data = output.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    precondition(process.terminationStatus == 0)
    let own = String(decoding: data, as: UTF8.self).split(separator: "\n")
        .filter { $0.contains("pid \(getpid())(") }
    let idleSleep = own.filter { $0.contains("PreventUserIdleSystemSleep") }
    precondition(idleSleep.count == (enabled ? 1 : 0), "Unexpected assertions: \(own)")
    precondition(!own.contains { $0.contains("PreventUserIdleDisplaySleep") })
    precondition(!own.contains { $0.contains("PreventSystemSleep") })
}

@main
struct Tests {
    @MainActor
    static func main() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let delegate = AppDelegate()
        delegate.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        precondition(delegate.statusItem.isVisible)
        let menu = delegate.statusItem.menu!
        menu.update()
        let toggleIndex = menu.indexOfItem(withTitle: "Keep Mac Awake")
        let toggle = menu.item(at: toggleIndex)!
        let button = delegate.statusItem.button!
        let onImage = button.image
        precondition(button.isEnabled && toggle.isEnabled && toggle.state == .on)
        precondition(onImage != nil && button.toolTip?.contains("is on") == true)
        precondition(menu.item(withTitle: "Open at Login")?.isEnabled == true)
        precondition(menu.item(withTitle: "Quit Keep Awake")?.action == #selector(NSApplication.terminate(_:)))
        print("PASS  Visible status item with cup, sleep switch, login option and Quit")
        try checkSleepMode(enabled: true)
        print("PASS  Starts with idle system sleep blocked and display sleep allowed")

        menu.performActionForItem(at: toggleIndex)
        precondition(toggle.state == .off && button.image != nil && button.image != onImage)
        precondition(button.toolTip?.contains("is off") == true)
        try checkSleepMode(enabled: false)
        print("PASS  Turning off changes the cup and releases the assertion")

        menu.performActionForItem(at: toggleIndex)
        precondition(toggle.state == .on)
        try checkSleepMode(enabled: true)
        print("PASS  Turning back on restores a single assertion")

        delegate.applicationWillTerminate(Notification(name: NSApplication.willTerminateNotification))
        try checkSleepMode(enabled: false)
        print("PASS  Quitting releases the assertion")
    }
}
