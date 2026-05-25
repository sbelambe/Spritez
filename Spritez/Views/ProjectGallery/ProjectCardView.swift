import SwiftUI

struct ProjectCardView: View {
    let project: SpriteProject
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Thumbnail area
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .frame(height: 120)

                if let firstSprite = project.sprites.first,
                   let firstFrame  = firstSprite.frames.first,
                   let img = LayerCompositor.thumbnail(
                       frame: firstFrame,
                       width: firstSprite.width,
                       height: firstSprite.height) {
                    Image(uiImage: img)
                        .interpolation(.none)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 100)
                } else {
                    Image(systemName: project.styleGuide.genre.icon)
                        .font(.largeTitle)
                        .foregroundStyle(.tertiary)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(project.name)
                    .font(.headline)
                    .lineLimit(1)

                Text(project.styleGuide.genre.rawValue + " · " + project.styleGuide.resolution.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if !project.sprites.isEmpty {
                    ProgressView(value: project.completionPercent, total: 100)
                        .tint(.accentColor)
                    Text("\(project.completedCount) / \(project.sprites.count) sprites")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Text(project.modifiedAt.formatted(.relative(presentation: .named)))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .background(Color(.systemGroupedBackground), in: .rect(cornerRadius: 12))
        .contextMenu {
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete Project", systemImage: "trash")
            }
        }
    }
}
