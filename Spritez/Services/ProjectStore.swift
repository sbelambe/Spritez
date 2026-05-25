import Foundation
import Observation

@Observable
final class ProjectStore {
    private(set) var projects: [SpriteProject] = []
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let sync    = iCloudSyncService.shared

    private var projectsDir: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("SpriteForge", isDirectory: true)
    }

    init() {
        createDirectoryIfNeeded()
        // Pull any iCloud files the device hasn't seen yet.
        sync.downloadMissing(into: projectsDir)
        loadAll()
    }

    // MARK: - CRUD

    func create(name: String, styleGuide: StyleGuide = .default) -> SpriteProject {
        let project = SpriteProject(name: name, styleGuide: styleGuide)
        projects.append(project)
        save(project)
        return project
    }

    func save(_ project: SpriteProject) {
        project.modifiedAt = Date()
        let dto = SpriteProjectData(from: project)
        guard let data = try? encoder.encode(dto) else { return }
        let url = projectFileURL(for: project.id)
        try? data.write(to: url)
        sync.upload(projectID: project.id, from: url)
    }

    func delete(_ project: SpriteProject) {
        projects.removeAll { $0.id == project.id }
        let url = projectFileURL(for: project.id)
        try? FileManager.default.removeItem(at: url)
        sync.delete(projectID: project.id)
    }

    // MARK: - Persistence

    private func loadAll() {
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: projectsDir, includingPropertiesForKeys: nil)
        else { return }

        projects = urls
            .filter { $0.pathExtension == "spriteforge" }
            .compactMap { url -> SpriteProject? in
                guard let data = try? Data(contentsOf: url),
                      let dto  = try? decoder.decode(SpriteProjectData.self, from: data)
                else { return nil }
                return dto.toProject()
            }
            .sorted { $0.modifiedAt > $1.modifiedAt }
    }

    private func projectFileURL(for id: UUID) -> URL {
        projectsDir
            .appendingPathComponent(id.uuidString)
            .appendingPathExtension("spriteforge")
    }

    private func createDirectoryIfNeeded() {
        try? FileManager.default.createDirectory(
            at: projectsDir, withIntermediateDirectories: true)
    }
}
