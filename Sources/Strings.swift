import Foundation

/// All user-facing text. StayLit is English only, whatever the system language.
enum Strings {
    static let toggle = "Keep Display On"
    static let launchAtLogin = "Launch at Login"
    static let approveLaunchAtLogin = "Launch at Login — Allow in System Settings…"
    static let launchAtLoginFailed = "Launch at Login — Couldn’t Change"
    static let quit = "Quit StayLit"

    static func state(isOn: Bool, failure: KeepAwake.Failure?) -> String {
        switch failure {
        case .create(let code):
            return "Off — couldn’t turn on (error \(hex(code)))"
        case .release(let code):
            return "On — couldn’t turn off; quit the app (error \(hex(code)))"
        case nil:
            return isOn ? "On — the display stays on" : "Off — system settings apply"
        }
    }

    private static func hex(_ code: Int32) -> String {
        String(format: "0x%08x", UInt32(bitPattern: code))
    }
}
