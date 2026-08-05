import Foundation

struct UserProfile: Codable, Identifiable {
    var id: UUID = UUID()
    var zodiacSign: ZodiacSign
    var mbtiType: MBTIType
    var nickname: String = ""
    var birthDate: Date?
    var createdAt: Date = Date()
    var starLabel: String = ""
    var gender: String? // "male" | "female" | "other"
    var birthYear: Int?
    
    var comboTag: String {
        "\(zodiacSign.symbol) \(zodiacSign.rawValue) · \(mbtiType.code)"
    }
    
    var isComplete: Bool {
        !nickname.isEmpty
    }
}
