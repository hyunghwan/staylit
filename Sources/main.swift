import AppKit
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let keepAwake = KeepAwake()
    private let strings = Strings.system
    private let menu = NSMenu()
    private let stateItem = NSMenuItem()
    private let toggleItem = NSMenuItem()
    private let loginItem = NSMenuItem()
    /// The login item status left behind by a failed change.
    private var loginFailure: SMAppService.Status?
    private var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let button = statusItem.button!
        button.target = self
        button.action = #selector(clicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])

        menu.autoenablesItems = false
        stateItem.isEnabled = false
        toggleItem.title = strings.toggle
        toggleItem.action = #selector(toggle)
        toggleItem.target = self
        loginItem.action = #selector(toggleLaunchAtLogin)
        loginItem.target = self
        menu.delegate = self
        let quit = NSMenuItem(title: strings.quit, action: #selector(NSApplication.terminate(_:)),
                              keyEquivalent: "q")
        menu.items = [stateItem, .separator(), toggleItem, .separator(), loginItem, .separator(), quit]

        update()
    }

    func applicationWillTerminate(_ notification: Notification) {
        keepAwake.turnOff()
    }

    /// The user can also change the login item in System Settings, so read it on every open.
    func menuNeedsUpdate(_ menu: NSMenu) {
        let status = SMAppService.mainApp.status
        loginItem.state = .off
        if status == .requiresApproval {
            loginItem.title = strings.approveLaunchAtLogin
            loginItem.state = .mixed
        } else if loginFailure == status {
            loginItem.title = strings.launchAtLoginFailed
        } else {
            loginItem.title = strings.launchAtLogin
            loginItem.state = status == .enabled ? .on : .off
        }
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        let before = service.status
        loginFailure = nil
        if before == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
            return
        }
        do {
            if before == .enabled { try service.unregister() } else { try service.register() }
        } catch {
            // A registration that only awaits approval is reported by the status instead.
            if service.status != .requiresApproval { loginFailure = service.status }
        }
        // Show a failure or a pending approval right away.
        if loginFailure != nil || service.status == .requiresApproval {
            DispatchQueue.main.async { self.showMenu() }
        }
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp
            || (event?.type == .leftMouseUp && event?.modifierFlags.contains(.control) == true) {
            showMenu()
        } else {
            toggle()
        }
    }

    @objc private func toggle() {
        keepAwake.toggle()
        update()
        // A failure has to be visible, not only in the tooltip.
        if keepAwake.failure != nil {
            DispatchQueue.main.async { self.showMenu() }
        }
    }

    /// The menu is attached only while open, so that a left click keeps toggling.
    private func showMenu() {
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    private func update() {
        let state = strings.state(isOn: keepAwake.isOn, failure: keepAwake.failure)
        stateItem.title = state
        toggleItem.state = keepAwake.isOn ? .on : .off

        let button = statusItem.button!
        button.image = StatusIcon.image(isOn: keepAwake.isOn)
        button.toolTip = "StayLit: \(state)"
        button.setAccessibilityLabel("StayLit: \(state)")
    }
}

let app = NSApplication.shared
let appDelegate = AppDelegate()
app.setActivationPolicy(.accessory)
app.delegate = appDelegate
app.run()
