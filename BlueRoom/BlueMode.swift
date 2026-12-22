import SwiftUI
import AppIntents

@MainActor
final class BlueMode: ObservableObject {
    static let shared = BlueMode()
    @Published var tab = 0
    @Published private(set) var active = false
    @Published var website: URL?
    @Published var feedback = ""
    private init() {}

    @discardableResult
    func receive(_ text: String) -> String {
        switch BlueCommand.parse(text, active: active) {
        case .enter:
            if !active {
                active = true
                tab = 0
                website = nil
            }
            feedback = "已进入蓝调模式"
        case .leave:
            active = false
            website = nil
            feedback = "已退出蓝调模式"
        case .platform(let source):
            UserDefaults.standard.set(source.rawValue, forKey: "music.source")
            website = nil
            tab = 0
            feedback = "已选择" + source.rawValue
        case .search(let title):
            let stored = UserDefaults.standard.string(forKey: "music.source") ?? ""
            let source = MusicSource(rawValue: stored) ?? .netease
            tab = 0
            website = source.search(title)
            feedback = website == nil ? "无法打开搜索" : "正在" + source.rawValue + "搜索"
        case .ignored:
            feedback = active ? "未识别口令，未执行操作" : "请先说「小爱同学，蓝调模式」"
        }
        return feedback
    }
}

struct EnterBlueModeIntent: AppIntent {
    static var title: LocalizedStringResource = "进入蓝调模式"
    static var openAppWhenRun: Bool = true
    @MainActor
    func perform() async throws -> some IntentResult {
        BlueMode.shared.receive("小爱同学，蓝调模式")
        return .result()
    }
}

struct ExitBlueModeIntent: AppIntent {
    static var title: LocalizedStringResource = "退出蓝调模式"
    static var openAppWhenRun: Bool = true
    @MainActor
    func perform() async throws -> some IntentResult {
        BlueMode.shared.receive("退出蓝调模式")
        return .result()
    }
}

struct BlueVoiceIntent: AppIntent {
    static var title: LocalizedStringResource = "执行蓝调口令"
    static var openAppWhenRun: Bool = true
    @Parameter(title: "口令文本") var phrase: String

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let response = BlueMode.shared.receive(phrase)
        return .result(value: response)
    }
}

struct ModePanel: View {
    @ObservedObject var mode: BlueMode
    @State private var expanded = false
    @State private var phrase = ""
    @FocusState private var typing: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Button {
                    expanded.toggle()
                    if !expanded { typing = false }
                } label: {
                    Label(mode.active ? "蓝调模式 · 手机端" : "蓝调口令",
                          systemImage: mode.active ? "waveform.circle.fill" : "text.bubble")
                        .font(.subheadline.bold())
                    Image(systemName: expanded ? "chevron.up" : "chevron.down").font(.caption)
                }.frame(minHeight: 44)
                Spacer()
                Button(mode.active ? "退出" : "进入模式") {
                    mode.receive(mode.active ? "退出蓝调模式" : "蓝调模式")
                    typing = false
                }.buttonStyle(.bordered).frame(minHeight: 44)
            }
            if expanded {
                Text("小爱同学，蓝调模式。").font(.headline)
                Text("在手机上用键盘听写或输入，点「执行」。音箱不会自动转发语音。")
                    .font(.footnote).foregroundStyle(.secondary)
                HStack {
                    TextField("输入或听写口令", text: $phrase)
                        .textFieldStyle(.roundedBorder).focused($typing)
                        .onSubmit { execute() }
                    Button("执行") { execute() }
                        .frame(minHeight: 44)
                        .disabled(phrase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                if mode.active {
                    Text("可说「切换到 QQ 音乐」「搜索晴天」「退出蓝调模式」。")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            if !mode.feedback.isEmpty {
                Text(mode.feedback).font(.footnote).padding(.bottom, 6)
            }
        }.padding(.horizontal, 18).background(.ultraThinMaterial)
    }

    private func execute() {
        mode.receive(phrase)
        phrase = ""
        typing = false
    }
}
