// SPDX-License-Identifier: Apache-2.0
import ArgumentParser
import CompanionUtilities
import CoreSimulator
import FBSimulatorControl
import Foundation
import SimUseCore

public struct IOSSimHardwareKeyboardCommand: SimUseExecutableCommand {
    public enum Action: String, ExpressibleByArgument {
        case connect, disconnect
    }

    public struct ExecutionResult: Codable {
        public let hardwareKeyboardConnected: Bool
    }

    public static let configuration = CommandConfiguration(
        commandName: "hardware-keyboard",
        abstract: "Connect or disconnect the selected simulator’s hardware keyboard.",
        discussion: """
        To show native keys, focus an editable field and disconnect the hardware keyboard.
        Run keyboard-state to check visibility after the animation. The application controls
        which input view appears. The setting also applies after this command exits.
        """
    )

    @Argument(help: "The hardware keyboard action: connect or disconnect.")
    public var action: Action

    @OptionGroup public var device: DeviceOptions
    @OptionGroup public var json: JSONOutputOptions

    public var jsonOutput: Bool { json.enabled }
    public var simulatorUDIDForDaemon: String? { device.resolved }

    public init() {}

    public mutating func resolveDeferredArguments() throws {
        try device.resolve()
        guard !PlatformRouter.looksLikeAndroid(device.resolved) else {
            throw CLIError(errorDescription: HIDKeyCommandHelp.androidUnsupportedMessage(
                verb: "ios hardware-keyboard", udid: device.resolved,
                guidance: "Use an iOS Simulator UDID to change its hardware keyboard connection."
            ))
        }
    }

    public func execute() async throws -> ExecutionResult {
        let logger = SimUseLogger()
        try await performEssentialSetup(logger: logger)
        let simulators = try await getSimulatorSet(deviceSetPath: nil, logger: logger, reporter: EmptyEventReporter.shared)
        guard let simulator = simulators.allSimulators.first(where: { $0.udid.caseInsensitiveCompare(device.resolved) == .orderedSame }) else {
            throw CLIError(errorDescription: "Simulator with UDID \(device.resolved) was not found.")
        }
        guard simulator.state == .booted else {
            throw CLIError(errorDescription: "Simulator \(simulator.udid) must be booted to change its hardware keyboard.")
        }

        let target = simulator.device
        guard target.responds(to: #selector(SimDevice.setHardwareKeyboardEnabled(_:keyboardType:))) else {
            throw CLIError(errorDescription: "This CoreSimulator version does not support changing the hardware keyboard.")
        }
        let connected = action == .connect
        try await simulator.apply(.hardwareKeyboard(connected))
        OutlineCache.invalidate(udid: simulator.udid)
        return ExecutionResult(hardwareKeyboardConnected: connected)
    }

    public func format(_ result: ExecutionResult) -> CommandOutput {
        .line(result.hardwareKeyboardConnected ? "Hardware keyboard connected." : "Hardware keyboard disconnected.")
    }
}
