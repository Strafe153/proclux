struct ProcessPrinter {
    private static let headers = [
        "PID",
        "USER",
        "PR",
        "NI",
        "VIRT",
        "RES",
        "SHR",
        "S",
        "%MEM",
        "TIME+",
        "COMMAND"
    ]

    static func render(_ table: ProcessTable) throws {
        let rows: [[String]] = table.processes.map { process -> [String] in
            [
                process.id,
                process.user,
                process.priority,
                process.niceValue,
                process.virtualMemorySize,
                process.residentMemorySize,
                process.sharedPages,
                process.status,
                process.memoryPercentage,
                process.timePlus,
                process.command,
            ]
        }

        let widths = headers.indices.map { index -> Int in
            max(headers[index].count, rows.map { $0[index].count }.max() ?? 0)
        }

        let header = formatRow(headers, widths: widths, isHeader: true)
        let separator = String(repeating: "-", count: header.count)
        let processRows = rows.map { formatRow($0, widths: widths) }
        let lines = ["\(table.statsLine)", "", header, separator] + processRows

        let tableStr = lines.joined(separator: "\n")

        print(tableStr)
    }

    private static func formatRow(
        _ values: [String],
        widths: [Int],
        isHeader: Bool = false
    ) -> String {
        let cells = values.enumerated().map { index, value -> String in
            let padding = String(repeating: " ", count: max(0, widths[index] - value.count))

            if isHeader || index == 1 || index == headers.count - 1 {
                return value + padding
            }

            return padding + value
        }

        return cells.joined(separator: "  ")
    }
}
