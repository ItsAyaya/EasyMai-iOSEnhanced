import os

enum Log {
    private static let subsystem = "com.easymai.app"
    static let net = Logger(subsystem: subsystem, category: "network")
    static let auth = Logger(subsystem: subsystem, category: "auth")
}
