import Foundation
import SwiftUI

enum Level: Int, CaseIterable {
    case l1 = 1
    case l2 = 2
    case l3 = 3
    case l4 = 4
    
    var gridSize: Int {
        switch self {
        case .l1: return 3
        case .l2: return 4
        case .l3: return 6
        case .l4: return 9
        }
    }
    
    var litWindow: Double {
        switch self {
        case .l1: return 1.5
        case .l2: return 1.2
        case .l3: return 1.0
        case .l4: return 0.8
        }
    }
    
    var litCount: Int {
        switch self {
        case .l1, .l2, .l3: return 1
        case .l4: return 2
        }
    }
    
    var glowColor: Color {
        switch self {
        case .l1: return .green
        case .l2: return .blue
        case .l3: return .orange
        case .l4: return .red
        }
    }
    
    var timeRange: String {
        switch self {
        case .l1: return "0-15s"
        case .l2: return "15-30s"
        case .l3: return "30-45s"
        case .l4: return "45-60s"
        }
    }
    
    var cardCountLabel: String {
        switch self {
        case .l1: return "3 Cards"
        case .l2: return "4 Cards"
        case .l3: return "6 Cards"
        case .l4: return "9 Cards"
        }
    }
}
