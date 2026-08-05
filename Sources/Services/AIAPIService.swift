import Foundation

/// AI API 代理服务 —— 通过 Cloudflare Worker 转发到 DeepSeek
/// 安全: DeepSeek API Key 仅存在于 Worker 环境变量中，不落入客户端
final class AIAPIService {
    static let shared = AIAPIService()

    // MARK: - 配置 (从 Secrets 加载)

    private var workerURL: String { Secrets.shared.workerURL }
    private var appSecret: String { Secrets.shared.appSecret }

    // MARK: - 公开 API

    /// 发送聊天消息 (非流式)
    /// - Parameters:
    ///   - messages: 消息列表 (含 system prompt 和对话历史)
    ///   - deviceId: 设备标识，用于速率限制
    ///   - maxTokens: 最大生成 token 数
    ///   - temperature: 随机性 (0-1)
    /// - Returns: 回复文本，失败返回 nil
    func chat(
        messages: [ChatMessage],
        deviceId: String,
        maxTokens: Int = 800,
        temperature: Double = 0.7
    ) async throws -> String? {
        let requestBody = ChatRequest(
            messages: messages,
            stream: false,
            max_tokens: maxTokens,
            temperature: temperature
        )

        let data = try await sendRequest(body: requestBody, deviceId: deviceId)
        let response = try JSONDecoder().decode(ChatResponse.self, from: data)
        return response.choices.first?.message.content
    }

    /// 发送聊天消息 (流式)
    /// - Parameters:
    ///   - messages: 消息列表
    ///   - deviceId: 设备标识
    ///   - onToken: 每收到一个 token 时回调
    func chatStream(
        messages: [ChatMessage],
        deviceId: String,
        maxTokens: Int = 800,
        temperature: Double = 0.7,
        onToken: @escaping (String) -> Void,
        onComplete: @escaping () -> Void
    ) async throws {
        let requestBody = ChatRequest(
            messages: messages,
            stream: true,
            max_tokens: maxTokens,
            temperature: temperature
        )

        let encoder = JSONEncoder()
        let bodyData = try encoder.encode(requestBody)

        var urlRequest = URLRequest(url: URL(string: workerURL)!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(appSecret, forHTTPHeaderField: "X-App-Secret")
        urlRequest.setValue(deviceId, forHTTPHeaderField: "X-Device-Id")
        urlRequest.httpBody = bodyData

        let (bytes, _) = try await URLSession.shared.bytes(for: urlRequest)

        var buffer = ""
        for try await line in bytes.lines {
            guard line.hasPrefix("data: ") else { continue }
            let jsonStr = String(line.dropFirst(6))
            guard jsonStr != "[DONE]",
                  let chunkData = jsonStr.data(using: .utf8),
                  let chunk = try? JSONDecoder().decode(StreamChunk.self, from: chunkData)
            else { continue }

            if let content = chunk.choices.first?.delta.content {
                buffer += content
                onToken(content)
            }
        }

        onComplete()
    }

    // MARK: - 内部实现

    private func sendRequest(body: ChatRequest, deviceId: String) async throws -> Data {
        let encoder = JSONEncoder()
        let bodyData = try encoder.encode(body)

        var urlRequest = URLRequest(url: URL(string: workerURL)!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(appSecret, forHTTPHeaderField: "X-App-Secret")
        urlRequest.setValue(deviceId, forHTTPHeaderField: "X-Device-Id")
        urlRequest.httpBody = bodyData
        urlRequest.timeoutInterval = 15

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIAPIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200:
            return data
        case 401:
            throw AIAPIError.unauthorized
        case 429:
            throw AIAPIError.rateLimited
        case 502, 503:
            throw AIAPIError.serviceUnavailable
        default:
            throw AIAPIError.serverError(httpResponse.statusCode)
        }
    }
}

// MARK: - 错误类型

enum AIAPIError: LocalizedError {
    case invalidResponse
    case unauthorized
    case rateLimited
    case serviceUnavailable
    case serverError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "网络异常，请稍后重试"
        case .unauthorized:
            return "服务认证失败"
        case .rateLimited:
            return "今日提问次数已达上限，升级付费版可享无限次"
        case .serviceUnavailable:
            return "AI 服务繁忙，请稍后重试"
        case .serverError(let code):
            return "服务异常 (\(code))，请稍后重试"
        }
    }
}

// MARK: - 数据模型

struct ChatRequest: Codable {
    let messages: [ChatMessage]
    let stream: Bool
    let max_tokens: Int
    let temperature: Double
}

struct ChatMessage: Codable {
    let role: String  // "system" | "user" | "assistant"
    let content: String
}

struct ChatResponse: Codable {
    let choices: [Choice]
    struct Choice: Codable {
        let message: ChatMessage
    }
}

struct StreamChunk: Codable {
    let choices: [StreamChoice]
    struct StreamChoice: Codable {
        let delta: ChatMessage
    }
}
