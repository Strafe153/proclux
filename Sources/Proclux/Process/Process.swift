enum ProcessError: Error {
    case parsingFailed
}

struct ProcessStat {
    let id: Int
    let priority: Int
    let niceValue: Int
    let virtualMemorySize: Int64
    let residentMemorySize: Int64
    let status: Character
    let userModeTime: Int
    let kernelModeTime: Int
    let startTime: Int
}

struct ProcessInfo {
    let id: Int
    let priority: Int
    let niceValue: Int
    let virtualMemorySize: Int
    let residentMemorySize: Int
    let status: Character

    let user: String
    let sharedPages: Int
    let memoryPercentage: Double
    let command: String
    let timePlus: String
}

struct ProcessInfoView {
    let id: String
    let priority: String
    let niceValue: String
    let virtualMemorySize: String
    let residentMemorySize: String
    let status: String

    let user: String
    let sharedPages: String
    let memoryPercentage: String
    let command: String
    let timePlus: String

    init(info: ProcessInfo) {
        self.id = String(info.id)
        self.priority = String(info.priority)
        self.niceValue = String(info.niceValue)
        self.virtualMemorySize = String(info.virtualMemorySize)
        self.residentMemorySize = String(info.residentMemorySize)
        self.status = String(info.status)
        self.user = info.user
        self.sharedPages = String(info.sharedPages)
        self.memoryPercentage = info.memoryPercentage.toString()
        self.command = info.command
        self.timePlus = info.timePlus
    }
}

struct ProcessTable {
    let statsLine: String
    let processes: [ProcessInfoView]

    init(statsLine: String, processes: [ProcessInfo]) {
        self.statsLine = statsLine
        self.processes = processes.map { ProcessInfoView(info: $0) }
    }
}
