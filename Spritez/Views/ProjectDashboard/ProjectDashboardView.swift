import SwiftUI

struct ProjectDashboardView: View {
    let project: SpriteProject
    let store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSprite: Sprite?
    @State private var showingAddSprite = false
    @State private var newSpriteName = ""
    @State private var newSpriteCategory = "Characters"
    @State private var selectedTab: DashboardTab = .checklist

    private let categories = ["Characters", "Environment", "Objects", "UI", "Effects"]

    enum DashboardTab: String, CaseIterable {
        case checklist = "Checklist"
        case sprites   = "Sprites"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("View", selection: $selectedTab) {
                    ForEach(DashboardTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                List {
                    Section { ProgressHeader(project: project) }

                    switch selectedTab {
                    case .checklist: checklistSections
                    case .sprites:   spriteSections
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle(project.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar { dashboardToolbar }
            .sheet(item: $selectedSprite) { sprite in
                NavigationStack {
                    DrawingCanvasView(sprite: sprite, project: project, store: store)
                }
            }
            .alert("New Sprite", isPresented: $showingAddSprite) {
                TextField("Sprite name", text: $newSpriteName)
                Picker("Category", selection: $newSpriteCategory) {
                    ForEach(categories, id: \.self) { Text($0).tag($0) }
                }
                Button("Add") {
                    guard !newSpriteName.isEmpty else { return }
                    _ = project.addSprite(name: newSpriteName, category: newSpriteCategory)
                    store.save(project)
                    newSpriteName = ""
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Enter a name for the new sprite.")
            }
        }
    }

    // MARK: - Checklist tab

    @ViewBuilder
    private var checklistSections: some View {
        if project.checklist.isEmpty {
            Section {
                Text("No checklist available for this genre.")
                    .foregroundStyle(.secondary)
                    .font(.callout)
            }
        } else {
            ForEach(project.checklist) { category in
                Section(category.name) {
                    ForEach(category.items) { item in
                        ChecklistRow(
                            item: item,
                            isComplete: project.isComplete(item)
                        ) {
                            openOrCreate(item: item)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Sprites tab

    @ViewBuilder
    private var spriteSections: some View {
        ForEach(categories, id: \.self) { category in
            let sprites = project.sprites.filter { $0.category == category }
            if !sprites.isEmpty {
                Section(category) {
                    ForEach(sprites) { sprite in
                        SpriteRow(sprite: sprite) { selectedSprite = sprite }
                    }
                    .onDelete { offsets in
                        let toRemove = offsets.map { sprites[$0] }
                        toRemove.forEach { sprite in
                            if let idx = project.sprites.firstIndex(where: { $0.id == sprite.id }) {
                                project.removeSprite(at: idx)
                            }
                        }
                        store.save(project)
                    }
                }
            }
        }

        let uncategorized = project.sprites.filter { !categories.contains($0.category) }
        if !uncategorized.isEmpty {
            Section("Other") {
                ForEach(uncategorized) { sprite in
                    SpriteRow(sprite: sprite) { selectedSprite = sprite }
                }
            }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var dashboardToolbar: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button("Close") { store.save(project); dismiss() }
        }
        ToolbarItem(placement: .primaryAction) {
            Button { showingAddSprite = true } label: {
                Label("Add Sprite", systemImage: "plus")
            }
        }
    }

    // MARK: - Actions

    private func openOrCreate(item: ChecklistItem) {
        let sprite = project.openOrCreateSprite(for: item)
        store.save(project)
        selectedSprite = sprite
    }
}

// MARK: - Progress header

private struct ProgressHeader: View {
    let project: SpriteProject

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(project.styleGuide.genre.rawValue, systemImage: project.styleGuide.genre.icon)
                    .font(.subheadline)
                Spacer()
                Text(project.styleGuide.resolution.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            let allItems = project.checklist.flatMap(\.items)
            let completed = allItems.filter { project.isComplete($0) }.count
            let total = allItems.count

            if total > 0 {
                ProgressView(value: Double(completed), total: Double(total))
                    .tint(.green)
                Text("\(completed) of \(total) checklist items complete")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if !project.sprites.isEmpty {
                ProgressView(value: project.completionPercent, total: 100)
                    .tint(.green)
                Text("\(project.completedCount) of \(project.sprites.count) sprites complete · \(Int(project.completionPercent))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("No sprites yet. Use the checklist or tap + to start.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Checklist row

private struct ChecklistRow: View {
    let item: ChecklistItem
    let isComplete: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Completion indicator
                Image(systemName: isComplete ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isComplete ? .green : .secondary)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.body)
                        .foregroundStyle(isComplete ? .secondary : .primary)
                        .strikethrough(isComplete)

                    HStack(spacing: 6) {
                        TierBadge(tier: item.tier)

                        if item.recommendedFrames > 1 {
                            Text("\(item.recommendedFrames) frames")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }

                        if !item.notes.isEmpty {
                            Text(item.notes)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                        }
                    }
                }

                Spacer()

                // Linked sprite indicator
                if item.spriteId != nil {
                    Image(systemName: "paintbrush.pointed.fill")
                        .font(.caption)
                        .foregroundStyle(Color.accentColor)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct TierBadge: View {
    let tier: Int

    var color: Color {
        switch tier {
        case 1: return .green
        case 2: return .blue
        default: return .purple
        }
    }

    var label: String {
        switch tier {
        case 1: return "P"
        case 2: return "R"
        default: return "+"
        }
    }

    var help: String {
        switch tier {
        case 1: return "Prototype"
        case 2: return "Release"
        default: return "Polish"
        }
    }

    var body: some View {
        Text(label)
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 14, height: 14)
            .background(color, in: .circle)
            .help(help)
    }
}

// MARK: - Sprite row

private struct SpriteRow: View {
    let sprite: Sprite
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(.secondarySystemGroupedBackground))
                    if let firstFrame = sprite.firstFrame,
                       let img = LayerCompositor.thumbnail(
                           frame: firstFrame, width: sprite.width, height: sprite.height) {
                        Image(uiImage: img)
                            .interpolation(.none)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding(2)
                    } else {
                        Image(systemName: "square.dashed")
                            .foregroundStyle(.tertiary)
                    }
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(sprite.name).font(.body)
                    Text("\(sprite.frames.count) frame\(sprite.frames.count == 1 ? "" : "s") · \(sprite.width)×\(sprite.height)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if sprite.isComplete {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .buttonStyle(.plain)
    }
}
