import Synchronization

struct ProcessBuilder {
    static func buildTable(params: [Parameter]) throws -> ProcessTable {
        let processInfos = try buildProcessInfos(params)
        let organizedProcesses = ParamApplier.applyParameters(processInfos, params)
        let statsLine = try buildStatsLine(processes: processInfos)

        return ProcessTable(statsLine: statsLine, processes: organizedProcesses)
    }

    private static func buildProcessInfos(_ params: [Parameter]) throws -> [ProcessInfo] {
        let pIds = try ProcessReader.readProcessIds()
        var processesInfo: [ProcessInfo] = []

        for pId in pIds {
            let statInfo: ProcessStat = try ProcessReader.readProcessStatInfo(pId: pId)

            let pageSize = readPageSize()
            let residentMemorySizeB = statInfo.residentMemorySize * Int64(pageSize)

            let virtualMemSizeKb = toKilobytes(bytes: statInfo.virtualMemorySize)
            let residentMemSizeKb = toKilobytes(bytes: residentMemorySizeB)

            let userId = try ProcessReader.readUserId(pId: pId)
            let username = try getUsername(userId: userId)

            let sharedPagesSizeKb = try getSharedPagesSizeKb(pId: pId)
            let memoryPercentage = try getMemoryPercentage(byteSize: residentMemorySizeB)

            let command = try ProcessReader.readCommand(pId: pId)

            let totalProcTime = statInfo.userModeTime + statInfo.kernelModeTime
            let timePlus = toMinutes(ticks: totalProcTime)

            let info = ProcessInfo(
                id: statInfo.id,
                priority: statInfo.priority,
                niceValue: statInfo.niceValue,
                virtualMemorySize: virtualMemSizeKb,
                residentMemorySize: residentMemSizeKb,
                status: statInfo.status,
                user: username,
                sharedPages: sharedPagesSizeKb,
                memoryPercentage: memoryPercentage,
                command: command,
                timePlus: timePlus,
            )

            processesInfo.append(info)
        }

        return processesInfo
    }

    private static func buildStatsLine(processes: [ProcessInfo]) throws -> String {
        var total = 0
        var running = 0
        var sleep = 0
        var diskSleep = 0
        var zombie = 0

        for proc in processes {
            switch proc.status {
                case "R":
                    running += 1
                case "S":
                    sleep += 1
                case "D":
                    diskSleep += 1
                case "Z":
                    zombie += 1
                default:
                    continue
            }
            
            total += 1
        }

        return String("Processes: \(total) total, \(running) running, \(sleep) sleep, \(diskSleep) d-sleep, \(zombie) zombie")
    }

    private static func getSharedPagesSizeKb(pId: Int) throws -> Int {
        let sharedPages = try ProcessReader.readSharedPages(pId: pId)
        let bytes = sharedPages * Int64(readPageSize())
        
        return toKilobytes(bytes: bytes)
    }

    private static func getMemoryPercentage(byteSize: Int64) throws -> Double {
        let totalMemory = try ProcessReader.readTotalMemory()
        let memoryPercentage = Double(byteSize) / Double(totalMemory) * 100

        return memoryPercentage
    }
}
