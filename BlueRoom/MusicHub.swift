import SwiftUI
import SafariServices
import UIKit

private struct Destination: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

private struct OfficialPage: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

struct MusicHub: View {
    @AppStorage("music.source") private var selected = MusicSource.netease.rawValue
    @State private var input = ""
    @ObservedObject var mode: BlueMode
    private var page: Destination? {
        get { mode.website.map { Destination(url: $0) } }
        nonmutating set { mode.website = newValue?.url }
    }
    @State private var notice = ""
    @FocusState private var editing: Bool

    private var keyword: String { input.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var source: MusicSource { MusicSource(rawValue: selected) ?? .netease }
    private var link: URL? { MusicSource.sharedLink(in: input) }
    private var containsURL: Bool {
        input.localizedCaseInsensitiveContains("://") || input.localizedCaseInsensitiveContains("www.")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Label("蓝调  /  音乐平台", systemImage: "waveform").font(.subheadline.bold()).foregroundStyle(.mint)
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField("歌名、歌手或分享链接", text: $input)
                            .focused($editing).submitLabel(.search)
                            .autocorrectionDisabled().textInputAutocapitalization(.never)
                            .onSubmit { browse() }
                        if !input.isEmpty {
                            Button { input = "" } label: {
                                Image(systemName: "xmark.circle.fill").frame(width: 44, height: 44)
                            }.accessibilityLabel("清空输入")
                        }
                    }.padding(.horizontal, 12).frame(minHeight: 56)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    if let url = link, let provider = MusicSource.source(for: url) {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(provider.rawValue, systemImage: "link").font(.headline)
                            Text(url.host ?? "").foregroundStyle(.secondary)
                        }
                        primary("打开分享链接", icon: "arrow.up.right.square") {
                            editing = false
                            UIApplication.shared.open(url, options: [.universalLinksOnly: true]) { ok in
                                if !ok { page = Destination(url: url) }
                            }
                        }
                        Button("在应用内查看网页") { browse() }.frame(minHeight: 44)
                    } else if containsURL {
                        Label("请使用网易云音乐、QQ 音乐或酷狗音乐的 HTTPS 分享链接。也可以直接输入歌名。", systemImage: "exclamationmark.circle")
                    } else {
                        ForEach(MusicSource.allCases) { provider in
                            providerRow(provider)
                        }
                        primary(keyword.isEmpty ? "浏览" + source.rawValue : "在" + source.rawValue + "搜索", icon: "safari") {
                            browse()
                        }
                        Button {
                            editing = false
                            if !keyword.isEmpty {
                                UIPasteboard.general.setItems([["public.utf8-plain-text": keyword]],
                                    options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(180)])
                            }
                            launch(source.launchers[...], fallback: source.search(keyword))
                        } label: {
                            Label(keyword.isEmpty ? "打开音乐 App" : "复制关键词并打开 App", systemImage: "arrow.up.right")
                                .frame(maxWidth: .infinity, minHeight: 48)
                        }.buttonStyle(.bordered)
                        Text("网页不支持播放时，可打开音乐 App，在搜索框粘贴关键词。未能启动 App 时将尝试打开官网。")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Divider()
                    Label("用小米音箱播放", systemImage: "hifispeaker")
                        .font(.headline)
                    Text("先在 iPhone 控制中心选择已连接的小米蓝牙音箱，再到音乐平台点播放。切歌和会员授权由平台处理。")
                        .font(.subheadline).foregroundStyle(.secondary)
                }.padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(LinearGradient(colors: [Color.teal.opacity(0.20), Color.black], startPoint: .topLeading, endPoint: .bottomTrailing))
            .navigationTitle("找音乐")
            .sheet(item: Binding(get: { page }, set: { page = $0 })) { item in
                OfficialPage(url: item.url).ignoresSafeArea()
            }
            .alert("无法打开", isPresented: Binding(get: { !notice.isEmpty }, set: { if !$0 { notice = "" } })) {
                Button("好") { notice = "" }
            } message: { Text(notice) }
        }
    }

    private func primary(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon).font(.headline).frame(maxWidth: .infinity, minHeight: 46)
        }.buttonStyle(.borderedProminent).foregroundStyle(.black)
    }

    private func providerRow(_ provider: MusicSource) -> some View {
        let active = source == provider
        let tint: Color = provider == .qq ? .green : (provider == .kugou ? .cyan : .red)
        return Button {
            selected = provider.rawValue
            editing = false
        } label: {
            HStack(spacing: 16) {
                Image(systemName: provider == .qq ? "music.note" : (provider == .kugou ? "headphones" : "opticaldisc"))
                    .frame(width: 40, height: 40).background(tint.opacity(0.2), in: Circle()).foregroundStyle(tint)
                Text(provider.rawValue).font(.headline)
                Spacer()
                Image(systemName: active ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(active ? Color.mint : Color.secondary)
            }.padding(12)
                .background(active ? Color.mint.opacity(0.12) : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
        }.buttonStyle(.plain).accessibilityAddTraits(active ? .isSelected : [])
    }

    private func browse() {
        editing = false
        if let url = link { page = Destination(url: url); return }
        guard !containsURL, let url = source.search(keyword) else {
            notice = "请检查歌名或分享链接。"
            return
        }
        page = Destination(url: url)
    }

    private func launch(_ schemes: ArraySlice<String>, fallback: URL?) {
        guard let first = schemes.first, let url = URL(string: first) else {
            if let url = fallback { page = Destination(url: url) }
            else { notice = "请从主屏幕打开音乐 App。" }
            return
        }
        UIApplication.shared.open(url, options: [:]) { ok in
            if !ok { launch(schemes.dropFirst(), fallback: fallback) }
        }
    }
}

