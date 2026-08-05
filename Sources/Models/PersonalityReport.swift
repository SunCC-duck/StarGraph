import Foundation

struct SceneAdvice: Codable {
    var workplace: String
    var love: String
    var social: String
}

struct PersonalityReport: Codable, Identifiable {
    var id: UUID = UUID()
    var comboTag: String  // 如 "处女座 · INTJ"
    var starLabel: String  // 如 "理性策划师"
    var keywords: [String]
    var strengths: [String]
    var blindSpots: [String]
    var careerDirections: [String]
    var socialStyle: String
    var elementAnalysis: String
    var overallSummary: String
    var generatedAt: Date = Date()
    // V2.0 新增
    var isPremium: Bool = false
    var aiGeneratedContent: [String: String] = [:]
    var extendedKeywords: [String]?
    var extendedCareers: [String]?
    var sceneAdvice: SceneAdvice?
}
