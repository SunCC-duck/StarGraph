import Foundation

/// 匹配分析引擎：基于加权余弦相似度计算两人性格匹配度
struct MatchEngine {
    
    static func calculateMatch(userZodiac: ZodiacSign, userMBTI: MBTIType, targetZodiac: ZodiacSign, targetMBTI: MBTIType) -> MatchResult {
        let constellationScore = Double(ConstellationCompatibility.score(userZodiac, targetZodiac))
        let eiScore = calculateEIScore(userMBTI, targetMBTI)
        let snScore = calculateSNScore(userMBTI, targetMBTI)
        let tfScore = calculateTFScore(userMBTI, targetMBTI)
        let jpScore = calculateJPScore(userMBTI, targetMBTI)
        let mbtiScore = Double(eiScore + snScore + tfScore + jpScore) / 4.0
        let thinkingSync = (snScore * 65 + eiScore * 35) / 100
        let emotionalResonance = (tfScore * 60 + Int(constellationScore) * 40) / 100
        let lifeRhythm = (jpScore * 55 + eiScore * 45) / 100
        let overallScore = Int(constellationScore * 0.4 + mbtiScore * 0.6)
        let highlights = generateHighlights(zodiacScore: Int(constellationScore), eiScore: eiScore, snScore: snScore, tfScore: tfScore, jpScore: jpScore)
        let challenges = generateChallenges(zodiacScore: Int(constellationScore), eiScore: eiScore, snScore: snScore, tfScore: tfScore, jpScore: jpScore)
        let advice = generateRelationshipAdvice(overall: overallScore, userZodiac: userZodiac, targetZodiac: targetZodiac, userMBTI: userMBTI, targetMBTI: targetMBTI)
        let perspectives = generatePerspectives(userZodiac: userZodiac, userMBTI: userMBTI, targetZodiac: targetZodiac, targetMBTI: targetMBTI)
        return MatchResult(
            targetZodiac: targetZodiac,
            targetMBTI: targetMBTI,
            overallScore: overallScore,
            thinkingSync: thinkingSync,
            emotionalResonance: emotionalResonance,
            lifeRhythm: lifeRhythm,
            relationshipAdvice: advice,
            highlights: highlights,
            challenges: challenges,
            constellationScore: constellationScore,
            mbtiScore: mbtiScore,
            perspectives: perspectives
        )
    }
    
    private static func generatePerspectives(userZodiac: ZodiacSign, userMBTI: MBTIType, targetZodiac: ZodiacSign, targetMBTI: MBTIType) -> [Perspective] {
        let selfView = generateSelfPerspective(userZodiac: userZodiac, userMBTI: userMBTI, targetZodiac: targetZodiac, targetMBTI: targetMBTI)
        let otherView = generateOtherPerspective(userZodiac: userZodiac, userMBTI: userMBTI, targetZodiac: targetZodiac, targetMBTI: targetMBTI)
        let dynamics = generateDynamicsPerspective(userZodiac: userZodiac, userMBTI: userMBTI, targetZodiac: targetZodiac, targetMBTI: targetMBTI)
        return [
            Perspective(title: "我眼中的对方", icon: "🧠", content: selfView),
            Perspective(title: "对方眼中的我", icon: "💖", content: otherView),
            Perspective(title: "我们的关系动态", icon: "🌊", content: dynamics)
        ]
    }
    
    private static func generateSelfPerspective(userZodiac: ZodiacSign, userMBTI: MBTIType, targetZodiac: ZodiacSign, targetMBTI: MBTIType) -> String {
        let zodiacDesc = ConstellationCompatibility.description(userZodiac, targetZodiac)
        let eiDesc: String
        if userMBTI.ei != targetMBTI.ei {
            eiDesc = userMBTI.ei == .e ? "对方的内向让你感到神秘而有深度，你会不自觉地想了解更多。" : "对方的外向让你感受到一种扑面而来的活力，虽然有时让你应接不暇，却也让你感到被带动。"
        } else {
            eiDesc = userMBTI.ei == .e ? "你们都是外向型，相处时能量满满、话题不断，但也需要注意给彼此留出沉淀的空间。" : "你们都是内向型，彼此能理解那种需要独处充电的感受，在一起时可以享受高质量的安静相伴。"
        }
        return "\(zodiacDesc.prefix(zodiacDesc.count / 2))\(eiDesc)你的\(userMBTI.code)特质让你习惯以某种方式解读对方的行为，而对方的\(targetMBTI.code)×\(targetZodiac.rawValue)组合则带来了一种独特的磁场，让你既感到新鲜又充满好奇。"
    }
    
    private static func generateOtherPerspective(userZodiac: ZodiacSign, userMBTI: MBTIType, targetZodiac: ZodiacSign, targetMBTI: MBTIType) -> String {
        let tfDesc: String
        if userMBTI.tf != targetMBTI.tf {
            tfDesc = userMBTI.tf == .t ? "对方可能会觉得你的理性有时显得疏离，但他们也深深欣赏你的客观与可靠。" : "对方可能会觉得你的感性令人心动，但也偶尔会困惑于你以情绪主导的决策方式。"
        } else {
            tfDesc = userMBTI.tf == .f ? "你们都是感性主导，对方能在你身上感受到深度的情感共鸣，这种被理解的感觉非常珍贵。" : "你们都是理性主导，对方认可你的逻辑与条理，但在情感表达上可能需要你更多主动。"
        }
        let zodiacDesc: String = {
            switch targetZodiac.element {
            case .fire: return "作为一个火象星座，对方本能地被你的热情和行动力所吸引，他们欣赏你敢于做自己的勇气。"
            case .earth: return "作为一个土象星座，对方看重你的稳定和可靠，你给他们一种可以放心依靠的踏实感。"
            case .air: return "作为一个风象星座，对方被你思维的灵动和独特视角所吸引，和你聊天永远不觉得无聊。"
            case .water: return "作为一个水象星座，对方能感受到你内心那份深藏的温柔，你给他们一种安心袒露自己的安全感。"
            }
        }()
        return "\(zodiacDesc)\(tfDesc)在你们的关系中，对方会因你的\(userZodiac.rawValue)×\(userMBTI.code)特质而对你产生独特的信任和依赖。"
    }
    
    private static func generateDynamicsPerspective(userZodiac: ZodiacSign, userMBTI: MBTIType, targetZodiac: ZodiacSign, targetMBTI: MBTIType) -> String {
        let elementCombo = ConstellationCompatibility.tier(userZodiac, targetZodiac)
        let elementDesc: String
        switch elementCombo {
        case "best": elementDesc = "你们的星座元素天然互补，这种底层能量的契合让关系拥有很好的底色。"
        case "good": elementDesc = "你们的星座元素有一定默契，虽然不是天生绝配，但在一起能激发出不错的化学反应。"
        default: elementDesc = "你们的星座元素之间存在天然张力，这种差异既是挑战也是让你们关系更有深度和层次的原因。"
        }
        let jpDesc: String
        if userMBTI.jp != targetMBTI.jp {
            jpDesc = userMBTI.jp == .j ? "你喜欢规划和秩序，而对方更偏向随性灵活，这种差异可以成为互补：你提供框架，对方带来惊喜。" : "你享受随性自由，对方则偏爱计划分明，你们可以在规划与即兴之间找到一个美妙的平衡点。"
        } else {
            jpDesc = userMBTI.jp == .j ? "你们都是计划型，在一起时会共同构建有序的生活，但也要注意给彼此留一些自由发挥的余地。" : "你们都是随性型，相处氛围轻松自在，不过在某些重要决策上可能需要一起培养规划的习惯。"
        }
        return "\(elementDesc)\(jpDesc)当\(userZodiac.symbol)\(userMBTI.code)遇见\(targetZodiac.symbol)\(targetMBTI.code)，一段独特的关系动态就此展开。你们的互动充满了层次感和成长的可能。"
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
