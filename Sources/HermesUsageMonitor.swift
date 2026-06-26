import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let menu = NSMenu()
    private let summaryItem = NSMenuItem(title: "Loading usage…", action: nil, keyEquivalent: "")
    private let tokensItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let sessionsItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let platformsItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let updatedItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "⏳ GPT"
        statusItem.button?.toolTip = "Hermes / ChatGPT usage monitor"

        menu.addItem(summaryItem)
        menu.addItem(tokensItem)
        menu.addItem(sessionsItem)
        menu.addItem(platformsItem)
        menu.addItem(NSMenuItem.separator())

        let refreshItem = NSMenuItem(title: "Refresh Now", action: #selector(refreshNow), keyEquivalent: "r")
        refreshItem.target = self
        menu.addItem(refreshItem)

        menu.addItem(updatedItem)
        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        refreshNow()
        timer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            self?.refreshNow()
        }
    }

    @objc private func refreshNow() {
        statusItem.button?.title = "⏳ GPT"
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let result = Self.runHermesInsights()
            DispatchQueue.main.async { self?.apply(result) }
        }
    }

    private func apply(_ result: UsageResult) {
        if let error = result.error {
            statusItem.button?.title = "⚠️ GPT"
            summaryItem.title = "Unable to read usage"
            tokensItem.title = error
            sessionsItem.title = "Make sure hermes is installed and configured."
            platformsItem.title = ""
        } else {
            let tokenText = result.totalTokens.map(Self.compactNumber) ?? "—"
            statusItem.button?.title = "GPT \(tokenText)"
            summaryItem.title = "Last 7 days"
            tokensItem.title = "Total tokens: \(result.totalTokens.map(Self.decimal) ?? "—")"
            sessionsItem.title = "Sessions: \(result.sessions.map(String.init) ?? "—")   Messages: \(result.messages.map(String.init) ?? "—")"
            platformsItem.title = result.platforms.isEmpty ? "Platforms: —" : "Platforms: \(result.platforms.joined(separator: ", "))"
        }

        let df = DateFormatter()
        df.dateStyle = .none
        df.timeStyle = .medium
        updatedItem.title = "Updated: \(df.string(from: Date()))"
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    private static func runHermesInsights() -> UsageResult {
        let home = NSHomeDirectory()
        let candidates = [
            "\(home)/.local/bin/hermes",
            "/opt/homebrew/bin/hermes",
            "/usr/local/bin/hermes",
            "/usr/bin/hermes"
        ]
        guard let hermes = candidates.first(where: { FileManager.default.isExecutableFile(atPath: $0) }) else {
            return UsageResult(error: "hermes executable not found")
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: hermes)
        process.arguments = ["insights", "--days", "7"]
        process.environment = [
            "HOME": home,
            "PATH": "\(home)/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        ]

        let pipe = Pipe()
        let errPipe = Pipe()
        process.standardOutput = pipe
        process.standardError = errPipe

        do {
            try process.run()
            let deadline = Date().addingTimeInterval(45)
            while process.isRunning && Date() < deadline {
                Thread.sleep(forTimeInterval: 0.1)
            }
            if process.isRunning { process.terminate() }
            process.waitUntilExit()
        } catch {
            return UsageResult(error: error.localizedDescription)
        }

        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let err = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        if process.terminationStatus != 0 {
            return UsageResult(error: err.isEmpty ? "hermes insights exited with status \(process.terminationStatus)" : err.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        return parseInsights(output)
    }

    private static func parseInsights(_ text: String) -> UsageResult {
        var result = UsageResult()
        for rawLine in text.split(separator: "\n") {
            let line = rawLine.replacingOccurrences(of: "│", with: " ").trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("Sessions:") {
                let nums = numbers(in: line)
                if nums.count > 0 { result.sessions = nums[0] }
                if nums.count > 1 { result.messages = nums[1] }
            } else if line.hasPrefix("Total tokens:") {
                result.totalTokens = numbers(in: line).first
            } else if isPlatformLine(line) {
                let name = String(line.split(whereSeparator: { $0 == " " || $0 == "\t" }).first ?? "")
                if !name.isEmpty { result.platforms.append(name) }
            }
        }
        return result
    }

    private static func isPlatformLine(_ line: String) -> Bool {
        let platforms = ["telegram", "cli", "discord", "slack", "whatsapp", "signal", "email", "sms", "matrix"]
        return platforms.contains { line.hasPrefix($0) }
    }

    private static func numbers(in s: String) -> [Int] {
        let regex = try! NSRegularExpression(pattern: #"[0-9][0-9,]*"#)
        let ns = s as NSString
        return regex.matches(in: s, range: NSRange(location: 0, length: ns.length)).compactMap { match in
            Int(ns.substring(with: match.range).replacingOccurrences(of: ",", with: ""))
        }
    }

    private static func decimal(_ n: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        return f.string(from: NSNumber(value: n)) ?? String(n)
    }

    private static func compactNumber(_ n: Int) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", Double(n) / 1_000_000.0) }
        if n >= 1_000 { return String(format: "%.0fK", Double(n) / 1_000.0) }
        return String(n)
    }
}

struct UsageResult {
    var totalTokens: Int?
    var sessions: Int?
    var messages: Int?
    var platforms: [String] = []
    var error: String?
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
