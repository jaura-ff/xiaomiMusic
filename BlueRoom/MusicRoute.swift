import Foundation

enum MusicSource: String, CaseIterable, Identifiable {
    case netease = "网易云音乐"
    case qq = "QQ 音乐"
    case kugou = "酷狗音乐"
    var id: String { rawValue }

    var home: String {
        switch self {
        case .netease: return "https://music.163.com/"
        case .qq: return "https://y.qq.com/"
        case .kugou: return "https://www.kugou.com/"
        }
    }

    var launchers: [String] {
        switch self {
        case .netease: return ["orpheuswidget://", "orpheus://"]
        case .qq: return ["qqmusic://"]
        case .kugou: return ["kugouurl://"]
        }
    }

    func search(_ input: String) -> URL? {
        let term = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if term.isEmpty { return URL(string: home) }
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        guard let q = term.addingPercentEncoding(withAllowedCharacters: allowed) else { return nil }
        switch self {
        case .netease: return URL(string: home + "#/search/m/?s=" + q + "&type=1")
        case .qq: return URL(string: home + "n/ryqq/search?t=song&w=" + q)
        case .kugou: return URL(string: home + "yy/html/search.html#searchType=song&searchKey=" + q)
        }
    }

    static func source(for url: URL) -> MusicSource? {
        guard url.scheme?.lowercased() == "https", url.user == nil,
              url.password == nil, url.port == nil,
              let host = url.host?.lowercased() else { return nil }
        if host == "music.163.com" || host.hasSuffix(".music.163.com") ||
            host == "163cn.tv" || host.hasSuffix(".163cn.tv") { return .netease }
        if host == "y.qq.com" || host.hasSuffix(".y.qq.com") || host == "i.y.qq.com" { return .qq }
        if host == "kugou.com" || host.hasSuffix(".kugou.com") { return .kugou }
        return nil
    }

    static func sharedLink(in text: String) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        for result in detector.matches(in: text, range: range) {
            guard let url = result.url, source(for: url) != nil else { continue }
            return url
        }
        return nil
    }
}

// Input must come from an explicit user action or an authorized transcript source.
enum BlueCommand: Equatable {
    case enter, leave, platform(MusicSource), search(String), ignored

    static func parse(_ text: String, active: Bool) -> BlueCommand {
        let edges = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "，,。.!！?？、：:"))
        var body = text.trimmingCharacters(in: edges)
        if body.hasPrefix("小爱同学") {
            body = String(body.dropFirst(4)).trimmingCharacters(in: edges)
        }
        let key = body.components(separatedBy: edges).joined().lowercased()
        switch key {
        case "蓝调模式", "蓝调模式切换到我的自研系统": return .enter
        case "退出蓝调模式": return .leave
        default: break
        }
        guard active else { return .ignored }
        switch key {
        case "切换网易云", "切换网易云音乐", "切换到网易云", "切换到网易云音乐": return .platform(.netease)
        case "切换qq", "切换qq音乐", "切换到qq", "切换到qq音乐": return .platform(.qq)
        case "切换酷狗", "切换酷狗音乐", "切换到酷狗", "切换到酷狗音乐": return .platform(.kugou)
        default:
            guard body.hasPrefix("搜索") else { return .ignored }
            let term = String(body.dropFirst(2)).trimmingCharacters(in: edges)
            return term.isEmpty ? .ignored : .search(term)
        }
    }
}
