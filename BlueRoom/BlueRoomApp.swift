import SwiftUI
import AVFoundation
import MediaPlayer
import UniformTypeIdentifiers

@main
@MainActor
struct BlueRoomApp: App {
    @StateObject private var mode = BlueMode.shared
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                ModePanel(mode: mode)
                TabView(selection: $mode.tab) {
                    MusicHub(mode: mode).tabItem { Label("找音乐", systemImage: "music.note.list") }.tag(0)
                    ScenePanel().tabItem { Label("音箱遥控", systemImage: "hifispeaker") }.tag(1)
                    PlayerScreen().tabItem { Label("蓝牙播放", systemImage: "music.note") }.tag(2)
                }
            }.tint(.mint).preferredColorScheme(.dark)
        }
    }
}

struct VolumeBar: UIViewRepresentable {
    func makeUIView(context: Context) -> MPVolumeView { MPVolumeView(frame: .zero) }
    func updateUIView(_ view: MPVolumeView, context: Context) {}
}

struct PlayerScreen: View {
    @State private var songs: [URL] = []
    @State private var index = 0
    @State private var audio: AVAudioPlayer?
    @State private var importing = false
    @State private var message = ""
    @State private var route = ""
    @State private var bluetooth = false
    @State private var playing = false
    @State private var elapsed = 0.0
    private let session = AVAudioSession.sharedInstance()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.09, green: 0.24, blue: 0.27), .black], startPoint: .topLeading, endPoint: .bottom).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    HStack {
                        Text("蓝调").font(.title.bold())
                        Spacer()
                        Button("导入歌曲") { importing = true }.frame(minHeight: 48)
                    }
                    Label(route, systemImage: bluetooth ? "hifispeaker.fill" : "iphone")
                        .foregroundStyle(bluetooth ? Color.mint : Color.orange)
                    if !bluetooth {
                        Text("在系统设置中连接蓝牙音箱，再从控制中心选择音频输出。").font(.callout)
                    }
                    Image(systemName: "waveform").font(.system(size: 66))
                        .frame(width: 174, height: 174).background(.white.opacity(0.08), in: Circle())
                        .overlay(Circle().stroke(Color.mint, lineWidth: 3))
                    Text(songs.isEmpty ? "从「文件」选择音乐" : songs[index].deletingPathExtension().lastPathComponent)
                        .font(.title2.bold()).lineLimit(2)
                    ProgressView(value: min(elapsed, audio?.duration ?? 0), total: max(1, audio?.duration ?? 1))
                    HStack(spacing: 30) {
                        Button { move(-1) } label: { Image(systemName: "backward.end.fill").frame(width: 48,height: 48) }.accessibilityLabel("上一首")
                        Button { toggle() } label: {
                            Image(systemName: playing ? "pause.fill" : "play.fill")
                                .frame(width: 76,height: 76).background(Color.mint,in: Circle()).foregroundStyle(.black)
                        }.accessibilityLabel(playing ? "暂停" : "播放")
                        Button { move(1) } label: { Image(systemName: "forward.end.fill").frame(width: 48,height: 48) }.accessibilityLabel("下一首")
                    }.font(.title2).disabled(songs.isEmpty || !bluetooth)
                    HStack {
                        Image(systemName: "speaker.fill")
                        VolumeBar().frame(height: 32)
                        Image(systemName: "speaker.wave.3.fill")
                    }.disabled(!bluetooth)
                    Text(message).foregroundStyle(.orange)
                }.padding(26).multilineTextAlignment(.center)
            }
        }
        .preferredColorScheme(.dark).tint(.mint)
        .onAppear { refresh() }
        .onDisappear {
            if audio?.isPlaying == true {
                audio?.pause()
                try? session.setActive(false, options: .notifyOthersOnDeactivation)
                refresh()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)) { _ in
            audio?.pause()
            refresh()
        }
        .onReceive(Timer.publish(every: 0.4, on: .main, in: .common).autoconnect()) { _ in refresh() }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
            do {
                let urls = try result.get()
                guard !urls.isEmpty else { return }
                audio?.stop()
                audio = nil
                songs = urls
                index = 0
                message = ""
                refresh()
            } catch { message = error.localizedDescription }
        }
    }

    private func refresh() {
        let out = session.currentRoute.outputs
        route = out.map { $0.portName }.joined(separator: " · ")
        bluetooth = out.contains { $0.portType == .bluetoothA2DP }
        if !bluetooth { audio?.pause() }
        playing = audio?.isPlaying ?? false
        elapsed = audio?.currentTime ?? 0
    }

    private func move(_ step: Int) {
        guard !songs.isEmpty else { return }
        audio?.stop()
        audio = nil
        index = (index + step + songs.count) % songs.count
        toggle()
    }

    private func toggle() {
        defer { refresh() }
        if audio?.isPlaying == true { audio?.pause(); return }
        do {
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            refresh()
            guard bluetooth, !songs.isEmpty else { return }
            if audio == nil {
                let url = songs[index]
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                audio = try AVAudioPlayer(data: Data(contentsOf: url))
            }
            message = audio?.play() == true ? "" : "播放失败，请重新导入歌曲"
        } catch { message = error.localizedDescription }
    }
}
import Combine

struct ScenePanel: View {
    @Environment(\.openURL) private var openURL
    @State private var edit = false
    @State private var failed = false
    private let titles = ["播放", "暂停", "上一首", "下一首", "轻声", "日常"]
    private let symbols = ["play.fill","pause.fill","backward.end.fill","forward.end.fill","speaker.wave.1.fill","speaker.wave.2.fill"]
    @AppStorage("oh2p.names") private var saved = ""
    private func name(_ i: Int) -> String {
        let list = saved.components(separatedBy: "\n")
        return i < list.count ? list[i] : ""
    }
    private func binding(_ i: Int) -> Binding<String> {
        Binding(get: { name(i) }, set: { value in
            var list = titles.indices.map { name($0) }
            list[i] = value.replacingOccurrences(of: "\n", with: "")
            saved = list.joined(separator: "\n")
        })
    }
    private func run(_ i: Int) {
        var url = URLComponents()
        url.scheme = "shortcuts"
        url.host = "run-shortcut"
        url.queryItems = [URLQueryItem(name: "name", value: name(i).trimmingCharacters(in: .whitespacesAndNewlines))]
        guard let link = url.url else { failed = true; return }
        openURL(link) { accepted in failed = !accepted }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Label("OH2P   /   米家场景", systemImage: "hifispeaker.fill").foregroundStyle(.mint)
                    LazyVGrid(columns: [GridItem(.flexible()),GridItem(.flexible())], spacing: 12) {
                        ForEach(titles.indices, id: \.self) { i in
                            Button { run(i) } label: {
                                VStack(spacing: 10) {
                                    Image(systemName: symbols[i]).font(.title2)
                                    Text(titles[i]).bold()
                                    Text(name(i).isEmpty ? "未绑定" : name(i)).font(.caption).lineLimit(1)
                                }.frame(maxWidth: .infinity, minHeight: 116)
                            }.buttonStyle(.bordered).disabled(name(i).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    Text("先在米家创建手动场景，在快捷指令中试运行，再绑定名称。点按会打开快捷指令，执行结果请以音箱为准。").foregroundStyle(.secondary)
                    Button("绑定快捷指令") { edit = true }.buttonStyle(.borderedProminent).controlSize(.large)
                }.padding()
            }.navigationTitle("小米智能音箱 Pro").navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $edit) {
                NavigationStack {
                    Form {
                        ForEach(titles.indices, id: \.self) { i in
                            HStack {
                                Text(titles[i])
                                TextField("快捷指令完整名称", text: binding(i)).multilineTextAlignment(.trailing).autocorrectionDisabled()
                            }
                        }
                        Text("仅绑定自己已验证的指令。轻声、日常可分别绑定两档固定音量。留空停用。")
                    }.navigationTitle("绑定快捷指令").toolbar { Button("完成") { edit = false } }
                }
            }.alert("无法打开快捷指令，请检查是否已安装。", isPresented: $failed) { Button("好") {} }
        }
    }
}


