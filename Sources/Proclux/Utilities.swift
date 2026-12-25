import Foundation
import Synchronization

func toKilobytes(bytes: Int64) -> Int {
    return Int(bytes / 1024)
}

func toBytes(kiloBytes: Int64) -> Int64 {
    return kiloBytes * 1024
}

func toMinutes(ticks: Int) -> String {
    let ticksPerSecond = readClockTicksPerSecond()
    let seconds = Double(ticks) / Double(ticksPerSecond)
    let minutes = Int(seconds / 60)
    let remainingSeconds = seconds.truncatingRemainder(dividingBy: 60)
    
    return String(format: "%d:%05.2f", minutes, remainingSeconds)
}

private let users = Mutex<[Int: String]>([:])

func getUsername(userId: Int) throws -> String {
    users.withLock { users in
        if let storedUsername = users[userId] {
            return storedUsername
        }

        let resolved = readUsername(userId: userId)
        users[userId] = resolved

        return resolved
    }
}

extension Double {
    func toString() -> String {
        String(format: "%.2f", self)
    }
}
