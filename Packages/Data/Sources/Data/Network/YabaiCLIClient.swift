// Copyright (c) 2026 Jakub Kubiak.

import Domain
import Foundation

/// Executes commands against yabai's message interface.
internal struct YabaiCLIClient: Sendable {
    /// Path to the installed yabai executable.
    internal let executablePath: String

    /// Runs yabai with the supplied arguments and returns its standard output.
    /// - Parameter arguments: Command-line arguments passed to yabai.
    /// - Returns: Data written by yabai to standard output.
    internal func execute(arguments: [String]) throws -> Data {
        let process = Process()
        let outputPipe = Pipe()
        let errorPipe = Pipe()

        process.executableURL = URL(fileURLWithPath: executablePath)
        process.arguments = arguments
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        try process.run()

        let output = outputPipe.fileHandleForReading.readDataToEndOfFile()
        let error = errorPipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        guard process.terminationStatus == 0 else {
            let message = String(data: error, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            throw AppError.commandExecutionError(
                message?.isEmpty == false ? message ?? "yabai command failed" :
                    "yabai command failed with exit code \(process.terminationStatus)"
            )
        }

        return output
    }
}
