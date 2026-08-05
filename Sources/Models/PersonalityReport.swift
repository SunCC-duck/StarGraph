import Foundation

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
}
