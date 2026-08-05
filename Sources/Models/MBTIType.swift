import Foundation

struct MBTIType: Codable, Equatable, Hashable {
    var ei: EIDimension  // E/I
    var sn: SNDimension  // S/N
    var tf: TFDimension  // T/F
    var jp: JPDimension  // J/P
    
    var code: String {
        "\(ei.rawValue)\(sn.rawValue)\(tf.rawValue)\(jp.rawValue)"
    }
    
    var name: String {
        MBTIType.names[code] ?? code
    }
    
    var description: String {
        MBTIType.descriptions[code] ?? ""
    }
    
    var cognitiveStack: String {
        MBTIType.stacks[code] ?? ""
    }
    
    // MARK: - 临时测试用的维度分数
    var eiScore: Int = 0  // 正=E, 负=I
    var snScore: Int = 0  // 正=S, 负=N
    var tfScore: Int = 0  // 正=T, 负=F
    var jpScore: Int = 0  // 正=J, 负=P
    
    init() {
        self.ei = .e
        self.sn = .s
        self.tf = .t
        self.jp = .j
    }
    
    init(ei: EIDimension, sn: SNDimension, tf: TFDimension, jp: JPDimension,
         eiScore: Int = 0, snScore: Int = 0, tfScore: Int = 0, jpScore: Int = 0) {
        self.ei = ei
        self.sn = sn
        self.tf = tf
        self.jp = jp
        self.eiScore = eiScore
        self.snScore = snScore
        self.tfScore = tfScore
        self.jpScore = jpScore
    }
    
    // MARK: - All 16 type instances
    static let allTypes: [MBTIType] = {
        let codes = ["INTJ", "INTP", "ENTJ", "ENTP", "INFJ", "INFP", "ENFJ", "ENFP",
                     "ISTJ", "ISFJ", "ESTJ", "ESFJ", "ISTP", "ISFP", "ESTP", "ESFP"]
        return codes.compactMap { MBTIType(code: $0) }
    }()
    
    init?(code: String) {
        guard code.count == 4 else { return nil }
        let chars = Array(code.uppercased())
        guard let ei = EIDimension(rawValue: String(chars[0])),
              let sn = SNDimension(rawValue: String(chars[1])),
              let tf = TFDimension(rawValue: String(chars[2])),
              let jp = JPDimension(rawValue: String(chars[3])) else { return nil }
        self.ei = ei
        self.sn = sn
        self.tf = tf
        self.jp = jp
    }
    
    // MARK: - All 16 types
    static let names: [String: String] = [
        "INTJ": "建筑师",
        "INTP": "逻辑学家",
        "ENTJ": "指挥官",
        "ENTP": "辩论家",
        "INFJ": "提倡者",
        "INFP": "调停者",
        "ENFJ": "主人公",
        "ENFP": "竞选者",
        "ISTJ": "物流师",
        "ISFJ": "守卫者",
        "ESTJ": "总经理",
        "ESFJ": "执政官",
        "ISTP": "鉴赏家",
        "ISFP": "探险家",
        "ESTP": "企业家",
        "ESFP": "表演者"
    ]
    
    static let descriptions: [String: String] = [
        "INTJ": "富有战略眼光，独立思考，善于系统规划。你像一位棋手，总能在复杂局面中找到最优解。",
        "INTP": "充满好奇心，热衷于探索真理和逻辑。你的大脑是一座永不停歇的实验室。",
        "ENTJ": "天生的领导者，果断高效，擅长组织和激励他人。你的目标是星辰大海。",
        "ENTP": "思维敏捷，创意无限，享受智力挑战。你总能看到别人看不到的可能性。",
        "INFJ": "敏感而深邃，有着强烈的使命感和同理心。你是那个默默改变世界的人。",
        "INFP": "理想主义者，忠于内心，追求意义与美好。你的灵魂是一首诗。",
        "ENFJ": "富有感染力，善于洞察他人的需求。你是人群中的光，温暖而坚定。",
        "ENFP": "热情洋溢，充满创意，热爱探索生活的可能性。你相信每个人都有无限潜力。",
        "ISTJ": "可靠务实，做事有条不紊。你是所有计划的基石，值得信赖。",
        "ISFJ": "温柔细腻，默默守护身边的人。你的善良是这个世界最珍贵的礼物。",
        "ESTJ": "高效务实，擅长管理和执行。你说到做到，是团队的定心丸。",
        "ESFJ": "热情周到，乐于助人，是社交圈的核心。你让每个人都感到被关心。",
        "ISTP": "冷静务实，擅长动手解决问题。你像一位匠人，能在任何领域找到最优解法。",
        "ISFP": "艺术气质，敏感细腻，享受当下的美好。你用独特的视角发现世界的美。",
        "ESTP": "行动力强，善于即兴应变。你活在当下，享受生活的每一刻精彩。",
        "ESFP": "活力四射，天生的表演者。你用快乐感染身边的人，是派对的生命。"
    ]
    
    static let stacks: [String: String] = [
        "INTJ": "Ni > Te > Fi > Se",
        "INTP": "Ti > Ne > Si > Fe",
        "ENTJ": "Te > Ni > Se > Fi",
        "ENTP": "Ne > Ti > Fe > Si",
        "INFJ": "Ni > Fe > Ti > Se",
        "INFP": "Fi > Ne > Si > Te",
        "ENFJ": "Fe > Ni > Se > Ti",
        "ENFP": "Ne > Fi > Te > Si",
        "ISTJ": "Si > Te > Fi > Ne",
        "ISFJ": "Si > Fe > Ti > Ne",
        "ESTJ": "Te > Si > Ne > Fi",
        "ESFJ": "Fe > Si > Ne > Ti",
        "ISTP": "Ti > Se > Ni > Fe",
        "ISFP": "Fi > Se > Ni > Te",
        "ESTP": "Se > Ti > Fe > Ni",
        "ESFP": "Se > Fi > Te > Ni"
    ]
}

enum EIDimension: String, Codable, CaseIterable {
    case e = "E"
    case i = "I"
    
    var label: String {
        switch self {
        case .e: return "外向 (Extraversion)"
        case .i: return "内向 (Introversion)"
        }
    }
}

enum SNDimension: String, Codable, CaseIterable {
    case s = "S"
    case n = "N"
    
    var label: String {
        switch self {
        case .s: return "实感 (Sensing)"
        case .n: return "直觉 (Intuition)"
        }
    }
}

enum TFDimension: String, Codable, CaseIterable {
    case t = "T"
    case f = "F"
    
    var label: String {
        switch self {
        case .t: return "思考 (Thinking)"
        case .f: return "情感 (Feeling)"
        }
    }
}

enum JPDimension: String, Codable, CaseIterable {
    case j = "J"
    case p = "P"
    
    var label: String {
        switch self {
        case .j: return "判断 (Judging)"
        case .p: return "感知 (Perceiving)"
        }
    }
}
