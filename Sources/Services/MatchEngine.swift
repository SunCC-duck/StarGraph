import Foundation

/// 匹配分析引擎：基于加权余弦相似度计算两人性格匹配度
struct MatchEngine {
    
    static func calculateMatch(userZodiac: ZodiacSign, userMBTI: MBTIType, targetZodiac: ZodiacSign, targetMBTI: MBTIType) -> MatchResult {
        let zodiacScore = calculateZodiacScore(userZodiac, targetZodiac)
        let eiScore = calculateEIScore(userMBTI, targetMBTI)
        let snScore = calculateSNScore(userMBTI, targetMBTI)
        let tfScore = calculateTFScore(userMBTI, targetMBTI)
        let jpScore = calculateJPScore(userMBTI, targetMBTI)
        let thinkingSync = (snScore * 65 + eiScore * 35) / 100
        let emotionalResonance = (tfScore * 60 + zodiacScore * 40) / 100
        let lifeRhythm = (jpScore * 55 + eiScore * 45) / 100
        let overallScore = (zodiacScore * 20 + eiScore * 15 + snScore * 25 + tfScore * 25 + jpScore * 15) / 100
        let highlights = generateHighlights(zodiacScore: zodiacScore, eiScore: eiScore, snScore: snScore, tfScore: tfScore, jpScore: jpScore)
        let challenges = generateChallenges(zodiacScore: zodiacScore, eiScore: eiScore, snScore: snScore, tfScore: tfScore, jpScore: jpScore)
        let advice = generateRelationshipAdvice(overall: overallScore, userZodiac: userZodiac, targetZodiac: targetZodiac, userMBTI: userMBTI, targetMBTI: targetMBTI)
        return MatchResult(targetZodiac: targetZodiac, targetMBTI: targetMBTI, overallScore: overallScore, thinkingSync: thinkingSync, emotionalResonance: emotionalResonance, lifeRhythm: lifeRhythm, relationshipAdvice: advice, highlights: highlights, challenges: challenges)
    }
    
    private static func calculateZodiacScore(_ a: ZodiacSign, _ b: ZodiacSign) -> Int {
        if a == b { return 85 }
        switch (a.element, b.element) {
        case (.fire, .air), (.air, .fire): return 90
        case (.earth, .water), (.water, .earth): return 88
        case (.fire, .fire): return 82
        case (.air, .air): return 78
        case (.earth, .earth): return 80
        case (.water, .water): return 84
        case (.fire, .earth), (.earth, .fire): return 55
        case (.fire, .water), (.water, .fire): return 40
        case (.air, .earth), (.earth, .air): return 60
        case (.air, .water), (.water, .air): return 65
        default: return 60
        }
    }
    
    private static func calculateEIScore(_ a: MBTIType, _ b: MBTIType) -> Int {
        if a.ei != b.ei { return 85 }
        if a.ei == .e && b.ei == .e { return 70 }
        return 75
    }
    
    private static func calculateSNScore(_ a: MBTIType, _ b: MBTIType) -> Int {
        a.sn == b.sn ? 85 : 50
    }
    
    private static func calculateTFScore(_ a: MBTIType, _ b: MBTIType) -> Int {
        if a.tf != b.tf { return 80 }
        if a.tf == .f && b.tf == .f { return 75 }
        return 65
    }
    
    private static func calculateJPScore(_ a: MBTIType, _ b: MBTIType) -> Int {
        if a.jp != b.jp { return 75 }
        if a.jp == .j && b.jp == .j { return 72 }
        return 65
    }
    
    private static func generateHighlights(zodiacScore: Int, eiScore: Int, snScore: Int, tfScore: Int, jpScore: Int) -> [String] {
        var highlights: [String] = []
        if zodiacScore >= 80 { highlights.append("星座元素高度契合，天然的好感与默契") }
        if eiScore >= 85 { highlights.append("性格内外互补，彼此提供不同的能量视角") }
        if snScore >= 85 { highlights.append("思维模式高度同频，沟通效率极高") }
        if tfScore >= 80 { highlights.append("情感与理性达到理想平衡，决策更全面") }
        if jpScore >= 75 { highlights.append("生活节奏互补，一个稳定一个灵活") }
        if highlights.isEmpty { highlights.append("虽然没有天生完美的契合点，但磨合空间很大") }
        return highlights
    }
    
    private static func generateChallenges(zodiacScore: Int, eiScore: Int, snScore: Int, tfScore: Int, jpScore: Int) -> [String] {
        var challenges: [String] = []
        if zodiacScore < 60 { challenges.append("星座元素存在天然差异，需要更多的理解与包容") }
        if eiScore < 75 { challenges.append("内外向差异可能影响社交节奏的协调") }
        if snScore < 60 { challenges.append("实感与直觉的思维差异可能导致沟通误会") }
        if tfScore < 70 { challenges.append("情感表达方式不同，需要主动确认对方的感受") }
        if jpScore < 70 { challenges.append("对计划和灵活性的态度不同，可能需要协调节奏") }
        if challenges.isEmpty { challenges.append("整体契合度高，但任何关系都需要持续的经营与沟通") }
        return challenges
    }
    
    private static func generateRelationshipAdvice(overall: Int, userZodiac: ZodiacSign, targetZodiac: ZodiacSign, userMBTI: MBTIType, targetMBTI: MBTIType) -> String {
        if overall >= 80 {
            return """
            你们的组合\(userZodiac.symbol)×\(targetZodiac.symbol)，配合\(userMBTI.code)与\(targetMBTI.code)的人格互补，是一段"天作之合"式的缘分。
            
            你们在核心维度上高度契合，无论是日常相处还是人生大事，都能找到共鸣点。不过，切莫将"天生匹配"当作理所当然——任何美好的关系，都需要双方持续投入经营。
            
            建议：你们非常适合做情感伴侣或事业搭档，彼此的理解无需多言。记住，在享受默契的同时，也要给彼此留出独处的空间。
            """
        } else if overall >= 65 {
            return """
            \(userZodiac.symbol)与\(targetZodiac.symbol)的相遇，加上\(userMBTI.code)与\(targetMBTI.code)的性格差异，这是一段需要用心经营的关系。
            
            你们在某些方面高度互补，在另一些方面则需要磨合。好事多磨，关系中的"摩擦"往往是彼此成长的催化剂。
            
            建议：多做"情感确认"——在产生分歧时，先共情再讨论。你们适合做互相促进的成长伙伴，也可以成为很好的朋友。如果是亲密关系，需要多一些耐心和沟通技巧。
            """
        } else {
            return """
            \(userZodiac.symbol)×\(targetZodiac.symbol)，\(userMBTI.code)×\(targetMBTI.code)——你们来自不同"星格"，差异大于相似。
            
            但这不意味着不可能。差异越大，跨越差异后的理解越深刻。很多伟大的合作关系诞生于起初的不合拍。
            
            建议：如果做朋友或同事，可以发挥各自的优势互补；如果是亲密关系，需要双方都有较强的包容心和沟通意愿。不妨先从共同爱好入手，逐步建立信任。
            """
        }
    }
}
