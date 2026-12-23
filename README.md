# LogKit

[简体中文](README.zh-CN.md) | English

LogKit provides category-based logging for Swift and Objective-C on iOS and macOS. Messages are evaluated on the calling thread only when a destination or observer accepts the level.

## Install

Add `https://github.com/BaiTu-iOS/LogKit.git` to your Xcode project or Swift package and select the `LogKit` product. Requires iOS 15 or macOS 12 or later.

## Swift

```swift
import LogKit

private let log = LogChannel("Network")

final class Connection {
    func didConnect() {
        log.info("Connected")
    }
}
```

LogKit 2.0 removes `@Logger` and SwiftSyntax. Replace each annotation with a file-level constant as shown above. Instance and static methods in the file can share `log`. Use distinct names for different categories in one file. If you used the prebuilt plugin, remove its `-load-plugin-executable` arguments from **Other Swift Flags**.

## Output and observation

By default, Info, Warning, Error and Fatal entries go to Apple unified logging. Install an object conforming to `LKLogDestination` on `LKLogCenter.shared().destination` to supply a file writer or another destination. Destination methods may run concurrently.

```swift
let observation = LKLogCenter.shared().observe(minimumLevel: .debug) { entry in
    // Consume entry.category and entry.message on the logging thread.
}
observation.cancel()
```

Keep the observation alive while collecting events. Its threshold is independent of the output destination. Releasing the observation stops delivery. Avoid logging credentials and personal data.

## Optional Debug console (iOS)

Select the additional `LogKitConsole` product to enable the in-app console. It depends only on `LogCore`; `LogKit` does not pull it in. All console source, including imports, observation and SQLite history, is enclosed in `#if DEBUG && canImport(UIKit)`. Release builds expose no console types and collect no console history. Do not define `DEBUG` in Release configurations. The product may remain in the dependency graph.

```swift
#if DEBUG && canImport(UIKit)
import LogKitConsole
#endif

// Call on the main thread after presenter has joined the host window.
#if DEBUG && canImport(UIKit)
LKLogConsole.shared.install()
LKLogConsole.shared.show(from: presenter)
#endif
```

The console supports live logs, level/category/time filters, full-text search, JSON details, and copying or sharing an individual message. Installation retains up to 5,000 entries with a 10 MiB text payload budget in local cache storage. Hiding or collapsing the UI keeps history collection running; `uninstall()` stops observation and collection without deleting existing cache files. Use `LKLogConsoleShakeWindow` as the host window in Debug builds for a shake-to-open entry point.

Migrated from BTLoggerConsole, this module uses separate `LogKitConsole` cache and preferences keys; it does not load the old component's history. xlog ZIP sharing is omitted because LogKit has no archive export API. The console retains the original component's Swift 5 language mode.

## Objective-C

```objc
@import LogCore;

LK_LOG_INFO("Network", @"Connected to %@", serverName);
```

Run `swift test` on macOS to verify the logging runtime.

## Mars file logging engine

Starting with 1.1.0, the LogKit product links Mars xlog on iOS. macOS uses the existing logging runtime.

Mars ships as `libmars.a` with headers in an XCFramework. Remove any manual `-framework mars` flags and `mars.framework` embed entries from the app target. SwiftPM links the library. Existing imports such as `#import <mars/xlog/appender.h>` stay unchanged.

The binary target downloads the pinned XCFramework ZIP and verifies its SHA-256. The [mars-source branch](https://github.com/BaiTu-iOS/LogKit/tree/mars-source) contains the xlog patches, licenses and rebuild script.
