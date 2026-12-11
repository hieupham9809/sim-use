// SPDX-License-Identifier: Apache-2.0
import ArgumentParser
import Foundation
import Testing
@testable import iOSSimBackend

struct HardwareKeyboardCommandTests {
    @Test(arguments: ["connect", "disconnect"])
    func resolvesSimulatorAction(_ action: String) throws {
        let udid = "D477476E-AF45-4C27-9588-313AC382B608"
        var command = try IOSSimHardwareKeyboardCommand.parse([action, "--device", udid, "--json"])
        try command.resolveDeferredArguments()
        #expect(command.simulatorUDIDForDaemon == udid)
        #expect(command.action.rawValue == action)
        #expect(command.jsonOutput)
    }

    @Test func rejectsAmbiguousToggle() {
        #expect(throws: (any Error).self) {
            try IOSSimHardwareKeyboardCommand.parse(["toggle"])
        }
    }

    @Test func rejectsAndroid() throws {
        var command = try IOSSimHardwareKeyboardCommand.parse(["connect", "--device", "emulator-5554"])
        #expect {
            try command.resolveDeferredArguments()
        } throws: { error in
            error.localizedDescription == "`ios hardware-keyboard` is not supported on Android (emulator-5554). Use an iOS Simulator UDID to change its hardware keyboard connection."
        }
    }
}
