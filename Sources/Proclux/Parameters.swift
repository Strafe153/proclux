enum Sort: String {
    case pid
    case user
    case priority = "pr"
    case nice = "ni"
    case virtualMemory = "virt"
    case residentMemory = "res"
    case sharedPages = "shr"
    case status = "s"
    case memoryPercentage = "mem"
    case time
    case command = "cmd"
}

enum Parameter {
    case count(Int)
    case sort(Sort)
}

enum ParamError: Error {
    case invalidFormat
    case notSupported
    case incorrectValue
}

enum ParamParser {
    static func parse() throws -> [Parameter] {
        let params = CommandLine.arguments.dropFirst()
        var parsed: [Parameter] = []

        for param in params {
            let parts = param.split(separator: "=", maxSplits: 1)

            guard parts.count == 2 else {
                throw ParamError.invalidFormat
            }

            let name = String(parts[0])
            let value = String(parts[1])

            switch name {
            case "-o":
                guard let sort = Sort(rawValue: value) else {
                    throw ParamError.incorrectValue
                }

                parsed.append(.sort(sort))
            case "-c":
                guard let count = Int(value), count > 0 else {
                    throw ParamError.incorrectValue
                }

                parsed.append(.count(count))
            default:
                throw ParamError.notSupported
            }
        }

        return parsed
    }
}

enum ParamApplier {
    static func applyParameters(_ processes: [ProcessInfo], _ params: [Parameter]) -> [ProcessInfo] {
        let sorted = applySort(processes, params)
        let prefixed = applyTake(sorted, params)

        return prefixed
    }

    private static func applySort(
        _ processes: [ProcessInfo],
        _ parameters: [Parameter]
    ) -> [ProcessInfo] {
        let sort = parameters.compactMap { parameter -> Sort? in
            guard case .sort(let value) = parameter else {
                return nil
            }

            return value
        }.first ?? .memoryPercentage

        switch sort {
        case .user:
            return processes.sorted { $0.user > $1.user }
        case .priority:
            return processes.sorted { $0.priority > $1.priority }
        case .nice:
            return processes.sorted { $0.niceValue > $1.niceValue }
        case .virtualMemory:
            return processes.sorted { $0.virtualMemorySize > $1.virtualMemorySize }
        case .residentMemory:
            return processes.sorted { $0.residentMemorySize > $1.residentMemorySize }
        case .sharedPages:
            return processes.sorted { $0.sharedPages > $1.sharedPages }
        case .status:
            return processes.sorted { $0.status > $1.status }
        case .memoryPercentage:
            return processes.sorted { $0.memoryPercentage > $1.memoryPercentage }
        case .time:
            return processes.sorted { $0.timePlus > $1.timePlus }
        case .command:
            return processes.sorted { $0.command > $1.command }
        default:
            return processes.sorted { $0.id > $1.id }
        }
    }

    private static func applyTake(
        _ processes: [ProcessInfo],
        _ parameters: [Parameter]
    ) -> [ProcessInfo] {
        let count = parameters.compactMap {
            guard case .count(let value) = $0 else { return nil }
            return value
        }.first ?? 10

        return Array(processes.prefix(count))
    }
}
