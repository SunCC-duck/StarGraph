import Foundation

struct Perspective: Codable, Equatable {
    var title: String
    var icon: String
    var content: String
}

struct MatchResult: Codable, Identifiable {
    var id: UUID = UUID()
    var targetZodiac: ZodiacSign
    var targetMBTI: MBTIType
    var overallScore: Int  // 0-100
    var thinkingSync: Int  // N/S维度 0-100
    var emotionalResonance: Int  // F/T维度 0-100
    var lifeRhythm: Int  // J/P维度 0-100
    var relationshipAdvice: String
    var highlights: [String]  // 拉高匹配度的维度
    var challenges: [String]  // 需要磨合的维度
    var date: Date = Date()
    // V2.0 新增
    var constellationScore: Double = 0
    var mbtiScore: Double = 0
    var perspectives: [Perspective] = []
}
