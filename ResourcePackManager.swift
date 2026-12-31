import Foundation
import SwiftUI
import UniformTypeIdentifiers
import ZIPFoundation
import UIKit
import SpriteKit

@MainActor
final class ResourcePackManager: ObservableObject {
    static let shared = ResourcePackManager()

    @Published private(set) var status = "尚未导入资源包"
    @Published private(set) var isImported = false
    @Published private(set) var textureCount = 0
    @Published private(set) var audioCount = 0
    @Published private(set) var levelCount = 0

    private(set) var resourceRoot: URL?
    private let folderName = "TankON_ImportedResources"

    private init() {
        let destination = documentsDirectory.appendingPathComponent(folderName, isDirectory: true)
        if FileManager.default.fileExists(atPath: destination.appendingPathComponent("manifest.json").path) {
            resourceRoot = destination
            loadManifest(at: destination)
            status = "已载入上次导入的资源包"
            isImported = true
        }
    }

    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    func importPack(from pickedURL: URL) throws {
        let hasAccess = pickedURL.startAccessingSecurityScopedResource()
        defer { if hasAccess { pickedURL.stopAccessingSecurityScopedResource() } }

        guard pickedURL.pathExtension.lowercased() == "img" else {
            throw ImportError.wrongFileType
        }

        let staging = documentsDirectory.appendingPathComponent("TankON_Import_Staging", isDirectory: true)
        let destination = documentsDirectory.appendingPathComponent(folderName, isDirectory: true)
        let fm = FileManager.default
        try? fm.removeItem(at: staging)
        try fm.createDirectory(at: staging, withIntermediateDirectories: true)

        do {
            guard let archive = Archive(url: pickedURL, accessMode: .read) else {
                throw ImportError.invalidArchive
            }
            var extractedFiles = 0
            for entry in archive {
                let relativePath = entry.path
                guard !relativePath.hasPrefix("/"),
                      !relativePath.split(separator: "/").contains("..") else {
                    throw ImportError.unsafeArchive
                }
                let outputURL = staging.appendingPathComponent(relativePath).standardizedFileURL
                let rootPath = staging.standardizedFileURL.path + "/"
                guard outputURL.path.hasPrefix(rootPath) else { throw ImportError.unsafeArchive }
                if entry.type == .directory {
                    try fm.createDirectory(at: outputURL, withIntermediateDirectories: true)
                } else {
                    try fm.createDirectory(at: outputURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                    _ = try archive.extract(entry, to: outputURL)
                    extractedFiles += 1
                }
            }

            let manifestURL = staging.appendingPathComponent("manifest.json")
            guard fm.fileExists(atPath: manifestURL.path) else { throw ImportError.missingManifest }
            let data = try Data(contentsOf: manifestURL)
            let manifest = try JSONDecoder().decode(ResourceManifest.self, from: data)
            guard manifest.format == "TankONiOS custom resource container" else {
                throw ImportError.unsupportedManifest
            }
            guard extractedFiles > 0,
                  fm.fileExists(atPath: staging.appendingPathComponent("Resources/Textures").path) else {
                throw ImportError.missingResources
            }

            try? fm.removeItem(at: destination)
            try fm.moveItem(at: staging, to: destination)
            resourceRoot = destination
            textureCount = manifest.textures
            audioCount = manifest.audio
            levelCount = manifest.levels
            isImported = true
            status = "导入成功：\(textureCount) 张贴图 · \(audioCount) 个音频 · \(levelCount) 个关卡"
        } catch {
            try? fm.removeItem(at: staging)
            throw error
        }
    }

    func texture(named name: String) -> SKTexture? {
        guard let root = resourceRoot else { return nil }
        let url = root.appendingPathComponent("Resources/Textures/\(name).png")
        guard let image = UIImage(contentsOfFile: url.path) else { return nil }
        return SKTexture(image: image)
    }

    func resourceURL(category: String, filename: String) -> URL? {
        guard let root = resourceRoot else { return nil }
        let url = root.appendingPathComponent("Resources/\(category)/\(filename)")
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    private func loadManifest(at root: URL) {
        do {
            let data = try Data(contentsOf: root.appendingPathComponent("manifest.json"))
            let manifest = try JSONDecoder().decode(ResourceManifest.self, from: data)
            textureCount = manifest.textures
            audioCount = manifest.audio
            levelCount = manifest.levels
        } catch {
            status = "已找到资源目录，但清单读取失败"
            isImported = false
        }
    }
}

private struct ResourceManifest: Decodable {
    let format: String
    let textures: Int
    let audio: Int
    let levels: Int
}

enum ImportError: LocalizedError {
    case wrongFileType, invalidArchive, unsafeArchive, missingManifest, unsupportedManifest, missingResources

    var errorDescription: String? {
        switch self {
        case .wrongFileType: return "请选择 .img 资源包文件。"
        case .invalidArchive: return "无法识别这个 IMG 文件，它不是有效的 ZIP 资源容器。"
        case .unsafeArchive: return "资源包包含不安全的文件路径，已停止导入。"
        case .missingManifest: return "资源包缺少 manifest.json，无法验证格式。"
        case .unsupportedManifest: return "资源包格式版本不受支持。"
        case .missingResources: return "资源包中没有找到贴图资源目录。"
        }
    }
}
