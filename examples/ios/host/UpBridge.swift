import Foundation
import UIKit

/// Decoded node matching the isomorphic JSON schema emitted by `up_ui.up`.
public struct UpWidgetNode: Decodable, Identifiable {
    public let kind: String
    public let id: String?
    public let text: String?
    public let props: [String: String]?
    public let children: [UpWidgetNode]?

    public var stableId: String {
        if let id, !id.isEmpty { return id }
        return "\(kind)_\(text ?? "")_\(props?.count ?? 0)"
    }

    public func prop(_ key: String, default fallback: String = "") -> String {
        props?[key] ?? fallback
    }

    public func propInt(_ key: String, default fallback: Int = 0) -> Int {
        if let raw = props?[key], let v = Int(raw) { return v }
        return fallback
    }

    public func propBool(_ key: String) -> Bool {
        props?[key] == "true"
    }
}

/// Native iOS SDK ecosystem adapter for UserDefaults, UIPasteboard, Haptics, URLs, and UIDevice.
public enum UpIosSdk {
    public static func defaultsSet(key: String, value: String) {
        UserDefaults.standard.set(value, forKey: "up.\(key)")
    }

    public static func defaultsGet(key: String, fallback: String = "") -> String {
        UserDefaults.standard.string(forKey: "up.\(key)") ?? fallback
    }

    public static func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
    }

    public static func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.impactOccurred()
    }

    public static func openUrl(_ raw: String) -> Bool {
        guard let url = URL(string: raw), UIApplication.shared.canOpenURL(url) else { return false }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        return true
    }

    public static func deviceInfoJson() -> String {
        let dev = UIDevice.current
        return "{\"name\":\"\(dev.name)\",\"model\":\"\(dev.model)\",\"systemName\":\"\(dev.systemName)\",\"systemVersion\":\"\(dev.systemVersion)\"}"
    }

    /// Intercepts `sdk:*` actions emitted by isomorphic `.up` apps and runs native iOS SDK APIs.
    @discardableResult
    public static func handleSdkAction(_ action: String, payload: String) -> Bool {
        if action.hasPrefix("sdk:haptic") {
            triggerHaptic(.medium)
            return true
        }
        if action.hasPrefix("sdk:copy:") {
            copyToClipboard(String(action.dropFirst(9)))
            triggerHaptic(.light)
            return true
        }
        if action.hasPrefix("sdk:defaults_save:") {
            defaultsSet(key: String(action.dropFirst(18)), value: payload)
            return true
        }
        if action.hasPrefix("sdk:open_url:") {
            return openUrl(String(action.dropFirst(13)))
        }
        return false
    }
}

/// Observable Swift bridge connecting SwiftUI / UIKit to `libupapp.a` (`runtime/ios_bridge.ll`).
@MainActor
public final class UpAppStore: ObservableObject {
    @Published public private(set) var root: UpWidgetNode?
    @Published public private(set) var memLiveBytes: Int64 = 0
    @Published public private(set) var lastRenderMs: Double = 0

    public init() {
        refreshInit()
    }

    public func refreshInit() {
        let t0 = CFAbsoluteTimeGetCurrent()
        guard let cptr = up_ios_init() else { return }
        defer { up_ios_free_str(cptr) }
        decodeAndUpdate(String(cString: cptr), startedAt: t0)
    }

    public func dispatch(_ action: String, payload: String = "") {
        guard !action.isEmpty else { return }
        if UpIosSdk.handleSdkAction(action, payload: payload) {
            rerender()
            return
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let cptr = action.withCString { aPtr in
            payload.withCString { pPtr in
                up_ios_dispatch(aPtr, pPtr)
            }
        }
        guard let cptr else { return }
        defer { up_ios_free_str(cptr) }
        decodeAndUpdate(String(cString: cptr), startedAt: t0)
    }

    public func rerender() {
        let t0 = CFAbsoluteTimeGetCurrent()
        guard let cptr = up_ios_render() else { return }
        defer { up_ios_free_str(cptr) }
        decodeAndUpdate(String(cString: cptr), startedAt: t0)
    }

    private func decodeAndUpdate(_ json: String, startedAt: CFAbsoluteTime) {
        if let data = json.data(using: .utf8),
           let decoded = try? JSONDecoder().decode(UpWidgetNode.self, from: data) {
            self.root = decoded
        }
        self.memLiveBytes = up_ios_mem_live()
        self.lastRenderMs = (CFAbsoluteTimeGetCurrent() - startedAt) * 1000.0
    }
}
