import Foundation

/// Korean when it is the preferred system language, English otherwise.
struct Strings {
    let korean: Bool

    static var system: Strings {
        Strings(korean: Locale.preferredLanguages.first?.hasPrefix("ko") ?? false)
    }

    var toggle: String { korean ? "화면 켜 두기" : "Keep Display On" }
    var launchAtLogin: String { korean ? "로그인 시 자동 실행" : "Launch at Login" }
    var approveLaunchAtLogin: String {
        korean ? "로그인 시 자동 실행 — 시스템 설정에서 허용 필요…"
               : "Launch at Login — Allow in System Settings…"
    }
    var launchAtLoginFailed: String {
        korean ? "로그인 시 자동 실행 — 변경 실패" : "Launch at Login — Couldn’t Change"
    }
    var quit: String { korean ? "StayLit 종료" : "Quit StayLit" }

    func state(isOn: Bool, failure: KeepAwake.Failure?) -> String {
        switch failure {
        case .create(let code):
            return korean ? "꺼짐 — 켜지 못했습니다 (오류 \(hex(code)))"
                          : "Off — couldn’t turn on (error \(hex(code)))"
        case .release(let code):
            return korean ? "켜짐 — 끄지 못했습니다. 앱을 종료하세요 (오류 \(hex(code)))"
                          : "On — couldn’t turn off; quit the app (error \(hex(code)))"
        case nil:
            if isOn { return korean ? "켜짐 — 화면이 꺼지지 않습니다" : "On — the display stays on" }
            return korean ? "꺼짐 — 시스템 설정을 따릅니다" : "Off — system settings apply"
        }
    }

    private func hex(_ code: Int32) -> String {
        String(format: "0x%08x", UInt32(bitPattern: code))
    }
}
