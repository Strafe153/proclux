import Foundation

struct ProcessReader {
    private static let rootDir = "/proc"

    private static let statusIndex = toStatIndex(2)
    private static let userModeTimeIndex = toStatIndex(13)
    private static let kernelModeTimeIndex = toStatIndex(14)
    private static let priorityIndex = toStatIndex(17)
    private static let niceValueIndex = toStatIndex(18)
    private static let startTimeIndex = toStatIndex(21)
    private static let virtualMemorySizeIndex = toStatIndex(22)
    private static let residentMemorySizeIndex = toStatIndex(23)

    private static let sharedPagesCountIndex = 2

    static func readProcessIds() throws -> [Int] {
        let fm = FileManager.default
        let dir = URL(fileURLWithPath: rootDir)
        let keys: [URLResourceKey] = [.isDirectoryKey]

        let directoryUrls = try fm.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles])

        let directoris = directoryUrls.compactMap {
            Int($0.lastPathComponent)
        }

        return directoris
    }

    static func readProcessStatInfo(pId: Int) throws -> ProcessStat {
        let content = try readPidProcFile(pId, "stat")
        let statusParts = try stripCommandName(value: content)

        guard
            statusParts.indices.contains(statusIndex),
            statusParts.indices.contains(priorityIndex),
            statusParts.indices.contains(niceValueIndex),
            statusParts.indices.contains(virtualMemorySizeIndex),
            statusParts.indices.contains(residentMemorySizeIndex),
            statusParts.indices.contains(userModeTimeIndex),
            statusParts.indices.contains(kernelModeTimeIndex),
            statusParts.indices.contains(startTimeIndex),
            let statusChar = statusParts[statusIndex].first,
            let priority = Int(statusParts[priorityIndex]),
            let niceValue = Int(statusParts[niceValueIndex]),
            let virtualMemorySize = Int64(statusParts[virtualMemorySizeIndex]),
            let residentMemorySize = Int64(statusParts[residentMemorySizeIndex]),
            let userModeTime = Int(statusParts[userModeTimeIndex]),
            let kernelModeTime = Int(statusParts[kernelModeTimeIndex]),
            let startTime = Int(statusParts[startTimeIndex])
        else {
            throw ProcessError.parsingFailed
        }

        let procInfo = ProcessStat(
            id: pId,
            priority: priority,
            niceValue: niceValue,
            virtualMemorySize: virtualMemorySize,
            residentMemorySize: residentMemorySize,
            status: statusChar,
            userModeTime: userModeTime,
            kernelModeTime: kernelModeTime,
            startTime: startTime)

        return procInfo
    }

    static func readSharedPages(pId: Int) throws -> Int64 {
        let content = try readPidProcFile(pId, "statm")
        let parts = content.split(separator: " ")

        guard
            parts.indices.contains(sharedPagesCountIndex),
            let sharedPagesCount = Int64(parts[sharedPagesCountIndex])
        else {
            throw ProcessError.parsingFailed
        }

        return sharedPagesCount
    }

    static func readTotalMemory() throws -> Int64 {
        let content = try readProcFile(fileName: "meminfo")

        for line in content.components(separatedBy: .newlines) {
            if line.contains("MemTotal") {
                let totalMemoryVariant = line
                    .split(whereSeparator: \.isWhitespace)
                    .compactMap({ Int64($0) })
                    .first

                guard let totalMemory = totalMemoryVariant else {
                    throw ProcessError.parsingFailed
                }

                return toBytes(kiloBytes: totalMemory)
            }
        }

        throw ProcessError.parsingFailed
    }

    static func readUserId(pId: Int) throws -> Int {
        let content = try readPidProcFile(pId, "status")

        for line in content.components(separatedBy: .newlines) {
            if line.contains("Uid") {
                let userIdVariant = line
                    .split(whereSeparator: \.isWhitespace)
                    .compactMap({ Int($0) })
                    .first

                guard let userId = userIdVariant else {
                    throw ProcessError.parsingFailed
                }

                return userId
            }
        }

        throw ProcessError.parsingFailed
    }

    static func readCommand(pId: Int) throws -> String {
        let content = try readPidProcFile(pId, "comm")

        guard content.count > 0 else {
            return ""
        }

        return content.trimmingCharacters(in: .newlines)
    }

    private static func readProcFile(fileName: String) throws -> String {
        let filePath = URL(fileURLWithPath: "\(rootDir)/\(fileName)")
        return try String(contentsOf: filePath, encoding: .ascii)
    }

    private static func readPidProcFile(_ pId: Int, _ fileName: String) throws -> String {
        return try readProcFile(fileName: "\(pId)/\(fileName)")
    }

    private static func toStatIndex(_ index: Int) -> Int {
        return index - 2
    }

    private static func stripCommandName(value: String) throws -> [Substring.SubSequence] {
        let closingParen = value.lastIndex(of: ")")

        guard let closingParen else {
            throw ProcessError.parsingFailed
        }

        let stripped = value[value.index(after: closingParen)...]

        return stripped.split(whereSeparator: \.isWhitespace)
    }
}
