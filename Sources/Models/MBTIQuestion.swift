import Foundation

struct MBTIQuestion: Identifiable, Codable {
    let id: Int
    let text: String
    let dimension: MBTIDimension
    let isReversed: Bool  // true表示选"同意"偏向后者（如I/S/T/P）
    
    enum MBTIDimension: String, Codable {
        case ei
        case sn
        case tf
        case jp
    }
}
