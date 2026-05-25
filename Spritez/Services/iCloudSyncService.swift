import Foundation

/// Mirrors project files to iCloud Documents.
///
/// IMPORTANT: This service requires the iCloud Documents entitlement
/// (com.apple.developer.ubiquity-container-identifiers) to be added in Xcode →
/// Signing & Capabilities → iCloud → iCloud Documents.
/// Without that entitlement, `ubiquityContainerURL` returns nil and all
/// operations become no-ops so the local-only path still works.
final class iCloudSyncService {

    static let shared = iCloudSyncService()

    private var iCloudDir: URL? {
        FileManager.default
            .url(forUbiquityContainerIdentifier: nil)?
            .appendingPathComponent("Documents/SpriteForge", isDirectory: true)
    }

    private init() {
        createCloudDirectoryIfNeeded()
    }

    // MARK: - Sync

    /// Copies a local project file to iCloud. Call after every save.
    func upload(projectID: UUID, from localURL: URL) {
        guard let dir = iCloudDir else { return }
        let destination = dir.appendingPathComponent(localURL.lastPathComponent)
        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: localURL, to: destination)
        } catch {
            // iCloud sync is best-effort; local data is always authoritative.
        }
    }

    /// Downloads all iCloud project files that don't exist locally.
    func downloadMissing(into localDir: URL) {
        guard let dir = iCloudDir else { return }
        guard let items = try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: [.ubiquitousItemIsDownloadingKey])
        else { return }

        for item in items where item.pathExtension == "spriteforge" {
            let local = localDir.appendingPathComponent(item.lastPathComponent)
            guard !FileManager.default.fileExists(atPath: local.path) else { continue }
            // Trigger download from iCloud if not yet materialised.
            try? FileManager.default.startDownloadingUbiquitousItem(at: item)
            // Copy once the file is local (may be empty on first call).
            if let data = try? Data(contentsOf: item) {
                try? data.write(to: local)
            }
        }
    }

    /// Removes the iCloud copy when a project is deleted locally.
    func delete(projectID: UUID) {
        guard let dir = iCloudDir else { return }
        let name = projectID.uuidString + ".spriteforge"
        let target = dir.appendingPathComponent(name)
        try? FileManager.default.removeItem(at: target)
    }

    // MARK: - Private

    private func createCloudDirectoryIfNeeded() {
        guard let dir = iCloudDir else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }
}
