import Foundation

struct DailyHoroscope: Codable, Identifiable {
    var id: UUID = UUID()
    var date: Date
    var overallRating: Int  // 1-5
    var loveRating: Int
    var careerRating: Int
    var wealthRating: Int
    var healthRating: Int
    var luckyColor: String
    var luckyNumber: Int
    var goodThings: [String]
    var avoidThings: [String]
    var dailyMotto: String
    var description: String
}
