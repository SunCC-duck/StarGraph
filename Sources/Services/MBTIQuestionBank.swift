import Foundation

struct MBTIQuestionBank {
    static let questions: [MBTIQuestion] = [
        // E/I 维度 (4题)
        MBTIQuestion(id: 1, text: "在社交聚会后，你通常会感到精力充沛", dimension: .ei, isReversed: false),
        MBTIQuestion(id: 2, text: "独处比参加社交活动更让你感到舒适", dimension: .ei, isReversed: true),
        MBTIQuestion(id: 3, text: "你更喜欢通过与他人讨论来形成自己的想法", dimension: .ei, isReversed: false),
        MBTIQuestion(id: 4, text: "你倾向于在表达想法前先在内心中深思熟虑", dimension: .ei, isReversed: true),
        
        // S/N 维度 (4题)
        MBTIQuestion(id: 5, text: "你更信任具体的、已验证的事实，而非抽象的理论", dimension: .sn, isReversed: false),
        MBTIQuestion(id: 6, text: "你经常能注意到事物之间的关联和模式", dimension: .sn, isReversed: true),
        MBTIQuestion(id: 7, text: "做事情时，你更看重实际操作而非新奇的想法", dimension: .sn, isReversed: false),
        MBTIQuestion(id: 8, text: "你经常沉浸在对未来的想象和可能性之中", dimension: .sn, isReversed: true),
        
        // T/F 维度 (4题)
        MBTIQuestion(id: 9, text: "做决策时，你更依赖客观逻辑而非个人感受", dimension: .tf, isReversed: false),
        MBTIQuestion(id: 10, text: "你常常能感同身受地理解他人的情绪", dimension: .tf, isReversed: true),
        MBTIQuestion(id: 11, text: "你认为公平公正比照顾每个人的感受更重要", dimension: .tf, isReversed: false),
        MBTIQuestion(id: 12, text: "看到别人受伤或难过，你内心也会感到很难受", dimension: .tf, isReversed: true),
        
        // J/P 维度 (4题)
        MBTIQuestion(id: 13, text: "你喜欢按计划行事，不喜欢临时变动", dimension: .jp, isReversed: false),
        MBTIQuestion(id: 14, text: "你享受随性而为、灵活应对各种变化", dimension: .jp, isReversed: true),
        MBTIQuestion(id: 15, text: "提前完成任务比拖到最后一刻更让你安心", dimension: .jp, isReversed: false),
        MBTIQuestion(id: 16, text: "deadline的压力反而能激发你最好的表现", dimension: .jp, isReversed: true)
    ]
    
    static func calculateType(scores: [MBTIQuestion.MBTIDimension: Int]) -> MBTIType {
        let eiScore = scores[.ei, default: 0]
        let snScore = scores[.sn, default: 0]
        let tfScore = scores[.tf, default: 0]
        let jpScore = scores[.jp, default: 0]
        
        return MBTIType(
            ei: eiScore >= 0 ? .e : .i,
            sn: snScore >= 0 ? .s : .n,
            tf: tfScore >= 0 ? .t : .f,
            jp: jpScore >= 0 ? .j : .p,
            eiScore: eiScore,
            snScore: snScore,
            tfScore: tfScore,
            jpScore: jpScore
        )
    }
}
