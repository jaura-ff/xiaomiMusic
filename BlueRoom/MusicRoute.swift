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
