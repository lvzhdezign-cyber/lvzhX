import SwiftUI
import UniformTypeIdentifiers

// MARK: - Cartoon Theme Colors & Modifiers
extension Color {
    static let bgCream = Color(red: 1.0, green: 0.97, blue: 0.90)
    static let cardYellow = Color(red: 1.0, green: 0.85, blue: 0.25)
    static let cardMint = Color(red: 0.45, green: 0.92, blue: 0.72)
    static let cardPink = Color(red: 1.0, green: 0.55, blue: 0.72)
    static let cardBlue = Color(red: 0.45, green: 0.78, blue: 1.0)
    static let inkBlack = Color(red: 0.10, green: 0.10, blue: 0.12)
}

struct CartoonCardStyle: ViewModifier {
    var bgColor: Color
    var isPressed: Bool = false

    func body(content: Content) -> some View {
        content
            .background(bgColor)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.inkBlack, lineWidth: 3.5)
            )
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.inkBlack)
                    .offset(x: isPressed ? 1 : 5, y: isPressed ? 1 : 5)
            )
            .offset(x: isPressed ? 3 : 0, y: isPressed ? 3 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isPressed)
    }
}

// MARK: - Main App View
struct ContentView: View {
    @State private var mascotBounce = false
    @State private var selectedTab = 0
    @State private var showImporter = false
    @State private var showExporter = false
    @State private var statusMessage = "Готов к работе · выберите версию iOS"
    @State private var plistDict: [String: Any] = [:]
    @State private var exportedDocument: PlistDocument?
    @State private var targetVersion: TargetIOSVersion = .v27

    @State private var tweaks: [GestaltTweak] = [
        GestaltTweak(title: "Dynamic Island", subtitle: "Включить остров на iPhone XR",
                     plistKey: "ArtworkDeviceSubType", icon: "capsule.fill", color: .cardPink,
                     isEnabled: false, fullyWorksOn: [.v27]),
        GestaltTweak(title: "Лимит зарядки 80%", subtitle: "Меню оптимизации батареи",
                     plistKey: "ChargingLimitSupported", icon: "battery.75percent", color: .cardMint,
                     isEnabled: false, fullyWorksOn: [.v18, .v27]),
        GestaltTweak(title: "Звук запуска", subtitle: "Boot Chime как на Mac",
                     plistKey: "BootChimeSupported", icon: "speaker.wave.3.fill", color: .cardYellow,
                     isEnabled: false, fullyWorksOn: [.v18, .v27]),
        GestaltTweak(title: "Stage Manager", subtitle: "Оконный режим интерфейса",
                     plistKey: "StageManagerSupported", icon: "macwindow.on.rectangle", color: .cardBlue,
                     isEnabled: false, fullyWorksOn: [.v27])
    ]

    var body: some View {
        ZStack {
            Color.bgCream.ignoresSafeArea()

            VStack(spacing: 16) {
                headerView

                versionPicker

                Text(statusMessage)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.inkBlack)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .modifier(CartoonCardStyle(bgColor: .white))

                HStack(spacing: 12) {
                    tabButton(title: "Твики Plist", index: 0, color: .cardYellow)
                    tabButton(title: "Система XR", index: 1, color: .cardMint)
                }
                .padding(.horizontal)

                if selectedTab == 0 {
                    tweaksScrollView
                } else {
                    deviceInfoView
                }
            }
            .padding(.top, 10)
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.propertyList, .xml, .data]) { result in
            handleFileImport(result)
        }
        .fileExporter(isPresented: $showExporter, document: exportedDocument, contentType: .propertyList, defaultFilename: "com.apple.MobileGestalt_lvzhX.plist") { result in
            switch result {
            case .success:
                statusMessage = "✅ Файл сохранён и готов к отправке!"
            case .failure(let error):
                statusMessage = "❌ Не удалось сохранить: \(error.localizedDescription)"
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                mascotBounce = true
            }
            statusMessage = "Готов к работе на iOS \(UIDevice.current.systemVersion)"
        }
    }

    // MARK: - Subviews
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("lvzhX")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.inkBlack)
                Text("Cartoon Gestalt & SysTool")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.inkBlack.opacity(0.7))
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.cardPink)
                    .frame(width: 58, height: 58)
                    .overlay(Circle().stroke(Color.inkBlack, lineWidth: 3.5))
                    .background(Circle().fill(Color.inkBlack).offset(x: 4, y: 4))

                Image(systemName: "bolt.shield.fill")
                    .font(.system(size: 26, weight: .black))
                    .foregroundColor(.inkBlack)
                    .offset(y: mascotBounce ? -4 : 4)
            }
        }
        .padding(.horizontal, 20)
    }

    private var versionPicker: some View {
        HStack(spacing: 12) {
            ForEach(TargetIOSVersion.allCases) { version in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                        targetVersion = version
                        statusMessage = "iOS \(version.rawValue) — \(version.supportLevel.label)"
                    }
                } label: {
                    VStack(spacing: 2) {
                        Text("iOS \(version.rawValue)")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                        Text(version.supportLevel.label)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.inkBlack)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .modifier(CartoonCardStyle(
                        bgColor: targetVersion == version ? version.badgeColor : .white,
                        isPressed: targetVersion == version
                    ))
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func tabButton(title: String, index: Int, color: Color) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                selectedTab = index
            }
        } label: {
            Text(title)
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundColor(.inkBlack)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .modifier(CartoonCardStyle(bgColor: selectedTab == index ? color : .white, isPressed: selectedTab == index))
        }
    }

    private var tweaksScrollView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach($tweaks) { $tweak in
                    TweakCardRow(tweak: $tweak, targetVersion: targetVersion)
                }

                HStack(spacing: 12) {
                    Button {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        showImporter = true
                    } label: {
                        Label("Открыть .plist", systemImage: "folder.fill")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundColor(.inkBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .modifier(CartoonCardStyle(bgColor: .cardBlue))
                    }

                    Button {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                        applyTweaksAndExport()
                    } label: {
                        Label("Собрать .plist", systemImage: "wand.and.stars")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundColor(.inkBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .modifier(CartoonCardStyle(bgColor: .cardMint))
                    }
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }

    private var deviceInfoView: some View {
        ScrollView {
            VStack(spacing: 14) {
                infoRow(title: "Устройство", value: UIDevice.current.model, color: .cardYellow)
                infoRow(title: "Версия системы", value: "iOS \(UIDevice.current.systemVersion)", color: .cardPink)
                infoRow(title: "Целевая версия", value: targetVersion.rawValue, color: .cardBlue)
                infoRow(title: "Оперативная память", value: "\(ProcessInfo.processInfo.physicalMemory / 1048576) МБ", color: .cardBlue)
                infoRow(title: "Активные ядра CPU", value: "\(ProcessInfo.processInfo.activeProcessorCount) ядер", color: .cardMint)
                infoRow(title: "Нагрев системы", value: thermalString(), color: .cardYellow)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }

    private func infoRow(title: String, value: String, color: Color) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.inkBlack)
            Spacer()
            Text(value)
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundColor(.inkBlack)
        }
        .padding(16)
        .modifier(CartoonCardStyle(bgColor: color))
    }

    private func thermalString() -> String {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: return "В норме ❄️"
        case .fair: return "Тёплый ☀️"
        case .serious: return "Горячий 🔥"
        case .critical: return "Перегрев 🚨"
        @unknown default: return "Неизвестно"
        }
    }

    // MARK: - Plist Logic
    private func handleFileImport(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            statusMessage = "❌ Импорт отменён"
            return
        }
        guard url.startAccessingSecurityScopedResource() else {
            statusMessage = "❌ Ошибка доступа к файлу"
            return
        }
        defer { url.stopAccessingSecurityScopedResource() }

        do {
            let data = try Data(contentsOf: url)
            let obj = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            guard let dict = obj as? [String: Any] else {
                statusMessage = "❌ Это не похоже на корректный .plist"
                return
            }
            plistDict = dict

            // Sync toggle states with whatever keys are already present in the imported file.
            for index in tweaks.indices {
                let key = tweaks[index].plistKey
                if let flag = dict[key] as? Bool {
                    tweaks[index].isEnabled = flag
                }
            }
            statusMessage = "📂 Импортировано: \(dict.count) ключей из \(url.lastPathComponent)"
        } catch {
            statusMessage = "❌ Ошибка чтения: \(error.localizedDescription)"
        }
    }

    private func applyTweaksAndExport() {
        var outputDict = plistDict
        for tweak in tweaks {
            outputDict[tweak.plistKey] = tweak.isEnabled
        }
        plistDict = outputDict
        exportedDocument = PlistDocument(dict: outputDict)
        showExporter = true
        statusMessage = "🧩 Собрано \(tweaks.filter { $0.isEnabled }.count) твиков для iOS \(targetVersion.rawValue)"
    }
}

#Preview {
    ContentView()
}
