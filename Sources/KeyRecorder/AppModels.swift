import AppKit
import Combine
import Foundation

struct DisplayInfo: Identifiable {
    let id: CGDirectDisplayID
    let name: String
    let size: CGSize

    var label: String {
        "\(name) - \(Int(size.width)) x \(Int(size.height))"
    }
}

struct OverlayBadge: Identifiable, Equatable {
    let id = UUID()
    let title: String
}

final class OverlayModel: ObservableObject {
    @Published private(set) var badges: [OverlayBadge] = []

    func push(_ title: String) {
        let badge = OverlayBadge(title: title)
        badges.append(badge)
        badges = Array(badges.suffix(6))

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
            self?.badges.removeAll { $0.id == badge.id }
        }
    }

    func clear() {
        badges.removeAll()
    }
}
