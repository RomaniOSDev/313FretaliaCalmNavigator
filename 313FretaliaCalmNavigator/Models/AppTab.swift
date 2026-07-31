import Foundation

enum AppTab: Int, CaseIterable, Identifiable {
    case mosaic
    case captions
    case stats
    case settings

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .mosaic: return "Mosaic"
        case .captions: return "Captions"
        case .stats: return "Stats"
        case .settings: return "Settings"
        }
    }

    var iconName: String {
        switch self {
        case .mosaic: return "square.grid.3x3.fill"
        case .captions: return "text.bubble.fill"
        case .stats: return "chart.xyaxis.line"
        case .settings: return "gearshape.fill"
        }
    }
}
