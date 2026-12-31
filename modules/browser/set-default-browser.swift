import AppKit

let workspace = NSWorkspace.shared
guard CommandLine.arguments.count == 2 else {
    fputs("Expected a browser bundle identifier.\n", stderr)
    exit(1)
}
let browserID = CommandLine.arguments[1]
guard let browser = workspace.urlForApplication(withBundleIdentifier: browserID) else {
    fputs("Browser not found: \(browserID)\n", stderr)
    exit(1)
}

for scheme in ["https", "http"] {
    let url = URL(string: "\(scheme)://example.com")!
    if let current = workspace.urlForApplication(toOpen: url),
       Bundle(url: current)?.bundleIdentifier == browserID {
        continue
    }

    let error = await withCheckedContinuation { continuation in
        workspace.setDefaultApplication(at: browser, toOpenURLsWithScheme: scheme) {
            continuation.resume(returning: $0)
        }
    }
    if let error {
        fputs("Could not set the \(scheme) handler: \(error.localizedDescription)\n", stderr)
        exit(1)
    }
}
