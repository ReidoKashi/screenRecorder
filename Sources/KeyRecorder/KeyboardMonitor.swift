import AppKit
import Foundation

final class KeyboardMonitor {
    private let onKeyPress: (String) -> Void
    private var keyDownMonitor: Any?
    private var flagsMonitor: Any?

    init(onKeyPress: @escaping (String) -> Void) {
        self.onKeyPress = onKeyPress
    }

    func start() {
        keyDownMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyDown(event)
        }

        flagsMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleFlagsChanged(event)
        }
    }

    func stop() {
        if let keyDownMonitor = keyDownMonitor {
            NSEvent.removeMonitor(keyDownMonitor)
        }

        if let flagsMonitor = flagsMonitor {
            NSEvent.removeMonitor(flagsMonitor)
        }

        keyDownMonitor = nil
        flagsMonitor = nil
    }

    private func handleKeyDown(_ event: NSEvent) {
        let title = KeyFormatter.displayText(for: event)

        guard !title.isEmpty else {
            return
        }

        DispatchQueue.main.async { [onKeyPress] in
            onKeyPress(title)
        }
    }

    private func handleFlagsChanged(_ event: NSEvent) {
        guard let title = KeyFormatter.modifierText(for: event) else {
            return
        }

        DispatchQueue.main.async { [onKeyPress] in
            onKeyPress(title)
        }
    }
}

enum KeyFormatter {
    private static let specialKeys: [UInt16: String] = [
        36: "Return",
        48: "Tab",
        49: "Space",
        51: "Delete",
        53: "Escape",
        71: "Clear",
        76: "Enter",
        96: "F5",
        97: "F6",
        98: "F7",
        99: "F3",
        100: "F8",
        101: "F9",
        103: "F11",
        105: "F13",
        106: "F16",
        107: "F14",
        109: "F10",
        111: "F12",
        113: "F15",
        114: "Help",
        115: "Home",
        116: "Page Up",
        117: "Forward Delete",
        118: "F4",
        119: "End",
        120: "F2",
        121: "Page Down",
        122: "F1",
        123: "Left",
        124: "Right",
        125: "Down",
        126: "Up"
    ]

    static func displayText(for event: NSEvent) -> String {
        let base = keyText(for: event)
        let modifiers = modifierSymbols(from: event.modifierFlags)
        let parts = modifiers + [base].filter { !$0.isEmpty }
        return parts.joined(separator: " ")
    }

    static func modifierText(for event: NSEvent) -> String? {
        switch event.keyCode {
        case 54, 55:
            return event.modifierFlags.contains(.command) ? "⌘" : nil
        case 58, 61:
            return event.modifierFlags.contains(.option) ? "⌥" : nil
        case 59, 62:
            return event.modifierFlags.contains(.control) ? "⌃" : nil
        case 56, 60:
            return event.modifierFlags.contains(.shift) ? "⇧" : nil
        case 57:
            return event.modifierFlags.contains(.capsLock) ? "Caps Lock" : nil
        case 63:
            return event.modifierFlags.contains(.function) ? "fn" : nil
        default:
            return nil
        }
    }

    private static func keyText(for event: NSEvent) -> String {
        if let specialKey = specialKeys[event.keyCode] {
            return specialKey
        }

        guard let characters = event.charactersIgnoringModifiers?
            .trimmingCharacters(in: .whitespacesAndNewlines),
            !characters.isEmpty else {
            return ""
        }

        return characters.uppercased()
    }

    private static func modifierSymbols(from flags: NSEvent.ModifierFlags) -> [String] {
        var symbols: [String] = []

        if flags.contains(.control) {
            symbols.append("⌃")
        }

        if flags.contains(.option) {
            symbols.append("⌥")
        }

        if flags.contains(.shift) {
            symbols.append("⇧")
        }

        if flags.contains(.command) {
            symbols.append("⌘")
        }

        return symbols
    }
}
