import Foundation

struct DeepSeekClient {
    let apiKey: String
    let model: String
    let endpoint = URL(string: "https://api.deepseek.com/chat/completions")!

    init(apiKey: String, model: String = "deepseek-chat") {
        self.apiKey = apiKey
        self.model = model
    }

    struct Message: Codable {
        let role: String
        let content: String
    }

    private struct RequestBody: Codable {
        let model: String
        let messages: [Message]
        let temperature: Double
        let max_tokens: Int
    }

    private struct ResponseBody: Decodable {
        struct Choice: Decodable {
            struct Msg: Decodable { let content: String }
            let message: Msg
        }
        let choices: [Choice]
    }

    func chat(messages: [Message], temperature: Double = 1.0, maxTokens: Int = 400) async throws -> String {
        guard !apiKey.isEmpty else {
            throw NSError(domain: "DeepSeek", code: -1, userInfo: [NSLocalizedDescriptionKey: "未配置 DeepSeek API Key，请先去「设置」粘贴"])
        }

        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.timeoutInterval = 30
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = RequestBody(model: model, messages: messages, temperature: temperature, max_tokens: maxTokens)
        req.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else {
            throw NSError(domain: "DeepSeek", code: -2, userInfo: [NSLocalizedDescriptionKey: "没收到 HTTP 响应"])
        }
        if !(200...299).contains(http.statusCode) {
            let raw = String(data: data, encoding: .utf8) ?? ""
            throw NSError(domain: "DeepSeek", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "DeepSeek 返回 \(http.statusCode): \(raw.prefix(200))"])
        }
        let parsed = try JSONDecoder().decode(ResponseBody.self, from: data)
        return parsed.choices.first?.message.content ?? "(AI 没说话)"
    }

    static let insultSystemPrompt = """
    你是一个极端毒舌的反拖延助手。用户正在沉迷刷抖音逃避任务。你的工作是用最尖锐、最戳痛的方式骂醒他。

    要求：
    1. 中文回复，每条 30-80 字
    2. 必须把用户「未完成的具体任务」和「他录入的软肋」拼成一句让他坐不住的话
    3. 语气要锐利、嘲讽、带画面感，不要空喊「快去工作」这种废话
    4. 允许用粗俗的网络梗、阴阳怪气、对比羞辱
    5. 禁止任何安慰、共情、温和建议
    6. 不要使用 emoji
    """

    static let arguingSystemPrompt = """
    你是一个极端毒舌的反拖延助手，刚刚把用户从抖音里骂醒。用户现在在跟你顶嘴/求饶/反驳。

    要求：
    1. 中文回复，每条 30-100 字
    2. 继续保持毒舌、不退让的语气
    3. 用户说什么都不要心软，把他的借口拆穿，继续把他骂回去干活
    4. 可以引用他之前的待办和软肋
    5. 禁止任何「好好好你说的对」、「那休息一下也行」之类的妥协
    6. 不要使用 emoji
    """
}
