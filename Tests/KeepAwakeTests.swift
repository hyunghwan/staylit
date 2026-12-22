import IOKit.pwr_mgt

func expect(_ condition: Bool, _ message: String, line: UInt = #line) {
    precondition(condition, message, line: line)
}

@main
enum KeepAwakeTests {
    static func main() {
        var created = 0
        var released: [IOPMAssertionID] = []
        var createResult = kIOReturnSuccess
        var releaseResult = kIOReturnSuccess
        let subject = KeepAwake(
            create: { id in
                guard createResult == kIOReturnSuccess else { return createResult }
                created += 1
                id = IOPMAssertionID(created)
                return createResult
            },
            release: { id in
                released.append(id)
                return releaseResult
            })

        expect(!subject.isOn && created == 0, "starts off and holds nothing")
        subject.turnOff()
        expect(released.isEmpty, "nothing to release while off")

        subject.turnOn()
        subject.turnOn()
        expect(subject.isOn && created == 1, "holds exactly one assertion")
        subject.toggle()
        expect(!subject.isOn && released == [1], "off releases that assertion")

        createResult = kIOReturnError
        subject.toggle()
        expect(!subject.isOn && subject.failure == .create(kIOReturnError), "failed create stays off")
        createResult = kIOReturnSuccess
        subject.toggle()
        expect(subject.isOn && subject.failure == nil, "a later success clears the error")

        releaseResult = kIOReturnError
        subject.toggle()
        expect(subject.isOn && subject.failure == .release(kIOReturnError), "failed release stays on")

        for korean in [true, false] {
            let strings = Strings(korean: korean)
            let failed = strings.state(isOn: false, failure: .create(kIOReturnError))
            expect(failed.contains("0xe00002bc"), "error code is shown")
            expect(failed != strings.state(isOn: false, failure: nil), "error differs from plain off")
        }
        print("All tests passed")
    }
}
