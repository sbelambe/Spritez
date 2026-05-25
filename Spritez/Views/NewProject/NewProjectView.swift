import SwiftUI

struct NewProjectView: View {
    @Environment(\.dismiss) private var dismiss
    let store: ProjectStore
    var onCreate: (SpriteProject) -> Void

    @State private var projectName = ""
    @State private var genre: GameGenre = .platformer
    @State private var resolution: SpriteResolution = .r16
    @State private var colorLimit = 16
    @State private var outlineStyle: OutlineStyle = .black
    @State private var shadingStyle: ShadingStyle = .cel2
    @State private var proportionStyle: ProportionStyle = .standard
    @State private var lightDirection: LightDirection = .topLeft
    @State private var animationLevel: AnimationLevel = .basic
    @State private var currentStep = 0

    private let totalSteps = 4

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress bar
                ProgressView(value: Double(currentStep + 1), total: Double(totalSteps))
                    .padding(.horizontal)
                    .padding(.top, 8)

                TabView(selection: $currentStep) {
                    nameAndGenreStep.tag(0)
                    resolutionStep.tag(1)
                    styleStep.tag(2)
                    reviewStep.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)

                // Navigation buttons
                HStack {
                    if currentStep > 0 {
                        Button("Back") { currentStep -= 1 }
                            .buttonStyle(.bordered)
                    }
                    Spacer()
                    if currentStep < totalSteps - 1 {
                        Button("Next") { currentStep += 1 }
                            .buttonStyle(.borderedProminent)
                            .disabled(currentStep == 0 && projectName.trimmingCharacters(in: .whitespaces).isEmpty)
                    } else {
                        Button("Create Project") { createProject() }
                            .buttonStyle(.borderedProminent)
                            .disabled(projectName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                .padding()
            }
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    // MARK: Steps

    private var nameAndGenreStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                StepHeader(step: 1, title: "Name & Genre", subtitle: "What kind of game are you making?")

                VStack(alignment: .leading, spacing: 8) {
                    Text("Project Name").font(.headline)
                    TextField("My Pixel Game", text: $projectName)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Game Genre").font(.headline)
                    ForEach(GameGenre.allCases) { g in
                        GenreRow(genre: g, isSelected: genre == g) { genre = g }
                    }
                }
            }
            .padding()
        }
    }

    private var resolutionStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                StepHeader(step: 2, title: "Canvas Size", subtitle: "Sprite resolution defines pixel density.")

                VStack(alignment: .leading, spacing: 12) {
                    Text("Resolution").font(.headline)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 12) {
                        ForEach(SpriteResolution.allCases) { res in
                            ResolutionCard(resolution: res, isSelected: resolution == res) {
                                resolution = res
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Color Limit").font(.headline)
                        Spacer()
                        Text("\(colorLimit)").foregroundStyle(.secondary)
                    }
                    Slider(value: Binding(
                        get: { Double(colorLimit) },
                        set: { colorLimit = Int($0) }
                    ), in: 2...64, step: 2)
                    Text("Fewer colors forces a cohesive palette.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .padding()
        }
    }

    private var styleStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                StepHeader(step: 3, title: "Style Guide", subtitle: "Defines the visual rules for every sprite.")

                StylePicker(title: "Outline Style", selection: $outlineStyle)
                StylePicker(title: "Shading Style", selection: $shadingStyle)
                StylePicker(title: "Proportions", selection: $proportionStyle)
                StylePicker(title: "Light Direction", selection: $lightDirection)
                StylePicker(title: "Animation", selection: $animationLevel)
            }
            .padding()
        }
    }

    private var reviewStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                StepHeader(step: 4, title: "Review", subtitle: "Confirm your project settings.")

                GroupBox("Project") {
                    LabeledContent("Name", value: projectName.isEmpty ? "—" : projectName)
                    LabeledContent("Genre", value: genre.rawValue)
                }

                GroupBox("Canvas") {
                    LabeledContent("Resolution", value: resolution.displayName)
                    LabeledContent("Color Limit", value: "\(colorLimit)")
                }

                GroupBox("Style") {
                    LabeledContent("Outlines", value: outlineStyle.rawValue)
                    LabeledContent("Shading", value: shadingStyle.rawValue)
                    LabeledContent("Proportions", value: proportionStyle.rawValue)
                    LabeledContent("Light", value: lightDirection.rawValue)
                    LabeledContent("Animation", value: animationLevel.rawValue)
                }
            }
            .padding()
        }
    }

    // MARK: Actions

    private func createProject() {
        let guide = StyleGuide(
            genre: genre, resolution: resolution,
            colorLimit: colorLimit, outlineStyle: outlineStyle,
            shadingStyle: shadingStyle, proportionStyle: proportionStyle,
            lightDirection: lightDirection, animationLevel: animationLevel
        )
        let project = store.create(name: projectName.trimmingCharacters(in: .whitespaces), styleGuide: guide)
        onCreate(project)
        dismiss()
    }
}

// MARK: - Sub-components

private struct StepHeader: View {
    let step: Int
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Step \(step)").font(.caption).foregroundStyle(.secondary).textCase(.uppercase)
            Text(title).font(.title2.bold())
            Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
        }
    }
}

private struct GenreRow: View {
    let genre: GameGenre
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: genre.icon)
                    .frame(width: 28)
                    .foregroundStyle(isSelected ? .white : .primary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(genre.rawValue).fontWeight(.medium)
                    Text(genre.description).font(.caption).foregroundStyle(isSelected ? .white.opacity(0.8) : .secondary)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark").foregroundStyle(.white)
                }
            }
            .padding(12)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
            .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

private struct ResolutionCard: View {
    let resolution: SpriteResolution
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                // Mini checkerboard preview
                CheckerboardPreview(size: resolution.rawValue)
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(isSelected ? Color.accentColor : .clear, lineWidth: 2))
                Text(resolution.displayName).font(.caption.bold())
            }
            .padding(8)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

private struct CheckerboardPreview: View {
    let size: Int
    var body: some View {
        Canvas { ctx, cgSize in
            let tileSize = cgSize.width / CGFloat(min(size, 8))
            for row in 0..<Int(cgSize.height / tileSize) + 1 {
                for col in 0..<Int(cgSize.width / tileSize) + 1 {
                    let color: Color = (row + col) % 2 == 0 ? .gray.opacity(0.3) : .gray.opacity(0.1)
                    ctx.fill(Path(CGRect(x: CGFloat(col) * tileSize, y: CGFloat(row) * tileSize,
                                        width: tileSize, height: tileSize)), with: .color(color))
                }
            }
        }
    }
}

private struct StylePicker<T: RawRepresentable & CaseIterable & Hashable>: View
    where T.RawValue == String, T.AllCases: RandomAccessCollection {
    let title: String
    @Binding var selection: T

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Picker(title, selection: $selection) {
                ForEach(Array(T.allCases), id: \.self) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}
