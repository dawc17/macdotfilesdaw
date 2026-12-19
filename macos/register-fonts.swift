// Registers font files for the current user through CoreText, the way Font Book does.
// Usage: swift register-fonts.swift <font file>...
//
// Fonts that Homebrew copies into ~/Library/Fonts aren't always picked up by macOS.
// Fonts that are already registered are skipped.

import CoreText
import Foundation

let paths = Array(CommandLine.arguments.dropFirst())
if paths.isEmpty {
    print("usage: swift register-fonts.swift <font file>...")
    exit(1)
}

let urls = paths.map { URL(fileURLWithPath: $0) } as CFArray
var failed = 0
let done = DispatchSemaphore(value: 0)

CTFontManagerRegisterFontURLs(urls, .user, true) { errors, finished in
    for error in (errors as? [CFError]) ?? [] {
        if CFErrorGetCode(error) == CTFontManagerError.alreadyRegistered.rawValue { continue }
        print("  error:", CFErrorCopyDescription(error) as String)
        failed += 1
    }
    if finished { done.signal() }
    return true
}
done.wait()

print(failed == 0 ? "  \(paths.count) font files registered" : "  \(failed) font files failed")
exit(failed == 0 ? 0 : 1)
