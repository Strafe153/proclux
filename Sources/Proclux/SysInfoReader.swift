import Glibc

func readClockTicksPerSecond() -> Int {
    return sysconf(Int32(_SC_CLK_TCK))
}

func readPageSize() -> Int {
    return sysconf(Int32(_SC_PAGESIZE))
}

func readUsername(userId: Int) -> String {
    guard let user = getpwuid(uid_t(userId)) else {
        return String(userId)
    }

    return String(cString: user.pointee.pw_name)
}
