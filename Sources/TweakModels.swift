import SwiftUI
import UniformTypeIdentifiers

// MARK: - Supported Target iOS Versions
enum TargetIOSVersion: String, CaseIterable, Identifiable {
    case v18 = "18.7.10"
    case v27 = "27.2.1"

    var id: String { rawValue }

    /// Whether every tweak in the list is expected to apply cleanly on this version.
    var supportLevel: SupportLevel {
        switch self {
        case .v18: return .partial
        case .v27: return .full
        }
    }

    var badgeColor: Color {
        switch supportLevel {
        case .partial: return .cardYellow
        case .full: return .cardMint
        }
    }
}

enum SupportLevel {
    case partial
    case full

    var label: String {
        switch self {
        case .partial: return "⚠️ Частичная поддержка"
        case .full: return "✅ Полная поддержка"
        }
    }
}

// MARK: - Tweak Model
struct GestaltTweak: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let plistKey: String
    let icon: String
    let color: Color
    var isEnabled: Bool
    /// Versions on which this specific tweak is known to apply fully.
    var fullyWorksOn: Set<TargetIOSVersion> = [.v27]
}

extension GestaltTweak {
    /// Per-tweak status given the currently selected target version.
    func status(for version: TargetIOSVersion) -> SupportLevel {
        fullyWorksOn.contains(version) ? .full : .partial
    }
}

// MARK: - Exportable Plist Document
struct PlistDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.propertyList, .xml, .data] }
    static var writableContentTypes: [UTType] { [.propertyList] }

    var dict: [String: Any]

    init(dict: [String: Any]) {
        self.dict = dict
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let format = PropertyListSerialization.PropertyListFormat.xml
        let obj = try PropertyListSerialization.propertyList(
            from: data, options: [], format: nil
        )
        self.dict = (obj as? [String: Any]) ?? [:]
        _ = format
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = try PropertyListSerialization.data(
            fromPropertyList: dict,
            format: .xml,
            options: 0
        )
        return FileWrapper(regularFileWithContents: data)
    }
}
