import Foundation

/// 星座兼容性分析：基于元素理论计算两个星座之间的匹配度
struct ConstellationCompatibility {
    
    /// 计算两个星座的契合度分数 (0-100)
    static func score(_ a: ZodiacSign, _ b: ZodiacSign) -> Int {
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

    /// 星座契合度等级
    static func tier(_ a: ZodiacSign, _ b: ZodiacSign) -> String {
        let s = score(a, b)
        if s >= 85 { return "best" }
        if s >= 70 { return "good" }
        return "challenging"
    }

    /// 返回星座兼容性的描述文本（中文，2-3句）
    static func description(_ a: ZodiacSign, _ b: ZodiacSign) -> String {
        if a == b {
            return "同为\(a.rawValue)，你们拥有相似的价值观和情感频率。彼此能深刻理解对方的需求与本能反应，默契度天然就很高。不过也需要注意，过于相似有时会放大彼此的缺点，需要保持一定的互补意识。"
        }
        switch (a.element, b.element) {
        case (.fire, .air), (.air, .fire):
            return "火与风的组合充满活力与灵感，火借风势越烧越旺，风遇火热力升腾。你们的交流总是火花四溅，彼此激励着对方不断突破边界，是天生的搭档。"
        case (.earth, .water), (.water, .earth):
            return "土与水相互滋养，水润土而肥沃，土载水而不散。你们的关系稳健而深沉，彼此给予安全感和情感滋养，是能够长久相伴的温润组合。"
        case (.fire, .fire):
            return "双火相遇，热情翻倍。你们都是行动派，能迅速点燃彼此的激情与创造力。但两团烈火也需注意分寸，偶尔的冷静和克制能让这段关系走得更远。"
        case (.air, .air):
            return "风与风的碰撞让思维自由翱翔，你们在精神层面高度共鸣，话题永远聊不完。不过双风组合有时缺乏落地感，需要有人在关键时刻拉回现实。"
        case (.earth, .earth):
            return "双土组合稳如磐石，你们拥有相同的节奏感和价值观，彼此是最可靠的依靠。缺点是可能过于务实而缺乏浪漫，记得偶尔为生活添一抹色彩。"
        case (.water, .water):
            return "双水相融，情感深沉而细腻。你们能敏锐捕捉彼此每一个微妙的情绪变化，共情力拉满。但也容易被对方的情绪漩涡裹挟，需要保持各自的情感边界。"
        case (.fire, .earth), (.earth, .fire):
            return "火与土是一对需要磨合的组合，火的热烈遇上土的沉稳，节奏往往不同频。火会觉得土过于慢热，土会觉得火太过冲动。但如果学会互相欣赏，火能带给土勇气，土能教会火沉淀。"
        case (.fire, .water), (.water, .fire):
            return "火与水天然存在张力，火的热烈可能让水感到灼烧，水的冷静也可能让火感到被浇灭。这是最具挑战的组合之一，但也是最有可能产生深刻化学反应的关系，需要双方都有极强的包容心。"
        case (.air, .earth), (.earth, .air):
            return "风与土的相遇，一个是天马行空的理想家，一个是脚踏实地的实干者。风可能会觉得土过于保守，土则觉得风不着边际。但如果能彼此借力，就能让梦想照进现实。"
        case (.air, .water), (.water, .air):
            return "风与水之间有一种微妙的张力，风需要自由的流动，水则渴望深度的连接。虽然节奏各异，但如果风愿意停下来倾听，水愿意给风留出空间，你们的关系可以充满灵性和温柔。"
        }
    }
}
