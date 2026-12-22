import Foundation

// Run on macOS with the command in README.md.
let query = "晴天 & A+B#50% / ?"
let expected = "%E6%99%B4%E5%A4%A9%20%26%20A%2BB%2350%25%20%2F%20%3F"
let urls: [MusicSource: String] = [
    .netease: "https://music.163.com/#/search/m/?s=" + expected + "&type=1",
    .qq: "https://y.qq.com/n/ryqq/search?t=song&w=" + expected,
    .kugou: "https://www.kugou.com/yy/html/search.html#searchType=song&searchKey=" + expected
]
for provider in MusicSource.allCases {
    precondition(provider.search("  " + query + " ")?.absoluteString == urls[provider])
    precondition(provider.search(" ")?.absoluteString == provider.home)
}
let items: [(MusicSource, String)] = [
    (.netease, "https://music.163.com/song?id=123"),
    (.netease, "https://163cn.tv/abcd"),
    (.qq, "https://c6.y.qq.com/base/fcgi-bin/u?share=123"),
    (.qq, "https://y.qq.com/n/ryqq/songDetail/abcd"),
    (.kugou, "https://t1.kugou.com/abc"),
    (.kugou, "https://www.kugou.com/song/abc.html")
]
for (source, address) in items {
    guard let url = MusicSource.sharedLink(in: "分享歌曲 " + address + " 来听听") else { fatalError(address) }
    precondition(MusicSource.source(for: url) == source)
}
for address in ["https://music.163.com.example.org", "https://y.qq.com@other.example", "http://www.kugou.com", "https://notkugou.com", "https://u@music.163.com", "https://y.qq.com:1234"] {
    precondition(MusicSource.source(for: URL(string: address)!) == nil)
}
print("MusicRoute tests passed")

for phrase in ["小爱同学，蓝调模式。", "小爱同学 蓝调模式", "蓝调模式", "小爱同学，蓝调模式。切换到我的自研系统"] {
    for active in [true, false] {
        precondition(BlueCommand.parse(phrase, active: active) == .enter)
    }
}
for other in ["小爱同学，打开客厅灯", "别开蓝调模式", "蓝调模式是什么", "小爱同学", "", "蓝调模式播放音乐"] {
    precondition(BlueCommand.parse(other, active: false) == .ignored)
}
precondition(BlueCommand.parse("小爱同学，退出蓝调模式。", active: true) == .leave)
precondition(BlueCommand.parse("搜索晴天", active: false) == .ignored)
precondition(BlueCommand.parse("切换QQ音乐", active: false) == .ignored)
precondition(BlueCommand.parse("小爱同学，切换到 QQ 音乐", active: true) == .platform(.qq))
precondition(BlueCommand.parse("切换网易云", active: true) == .platform(.netease))
precondition(BlueCommand.parse("切换到酷狗音乐", active: true) == .platform(.kugou))
precondition(BlueCommand.parse("搜索 A+B & C。", active: true) == .search("A+B & C"))
precondition(BlueCommand.parse("搜索", active: true) == .ignored)
precondition(BlueCommand.parse("小爱同学，关灯", active: true) == .ignored)
print("Blue mode command tests passed")
