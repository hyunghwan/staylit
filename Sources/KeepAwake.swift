import IOKit.pwr_mgt

/// Holds at most one "prevent idle display sleep" power assertion.
final class KeepAwake {
    typealias Create = (inout IOPMAssertionID) -> IOReturn
    typealias Release = (IOPMAssertionID) -> IOReturn

    enum Failure: Equatable {
        case create(IOReturn)
        case release(IOReturn)
    }

    private let create: Create
    private let release: Release
    private var assertion: IOPMAssertionID?
    private(set) var failure: Failure?

    var isOn: Bool { assertion != nil }

    init(create: @escaping Create = KeepAwake.systemCreate,
         release: @escaping Release = { IOPMAssertionRelease($0) }) {
        self.create = create
        self.release = release
    }

    func toggle() {
        if isOn { turnOff() } else { turnOn() }
    }

    func turnOn() {
        guard assertion == nil else { return }
        var id = IOPMAssertionID(0)
        let result = create(&id)
        if result == kIOReturnSuccess {
            assertion = id
            failure = nil
        } else {
            failure = .create(result)
        }
    }

    func turnOff() {
        guard let id = assertion else { return }
        let result = release(id)
        if result == kIOReturnSuccess {
            assertion = nil
            failure = nil
        } else {
            // The assertion may still be held, so keep reporting it as on.
            failure = .release(result)
        }
    }

    private static func systemCreate(_ id: inout IOPMAssertionID) -> IOReturn {
        IOPMAssertionCreateWithName(
            kIOPMAssertPreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            "StayLit is keeping the display on" as CFString,
            &id)
    }
}
