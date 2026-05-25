import SwiftUI

struct ProjectGalleryView: View {
    @State private var store = ProjectStore()
    @State private var showingNewProject = false
    @State private var selectedProject: SpriteProject?
    @State private var projectToDelete: SpriteProject?
    @State private var showingDeleteConfirmation = false

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 16)]

    var body: some View {
        NavigationStack {
            Group {
                if store.projects.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(store.projects) { project in
                                Button {
                                    selectedProject = project
                                } label: {
                                    ProjectCardView(project: project) {
                                        projectToDelete = project
                                        showingDeleteConfirmation = true
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("SpriteForge")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingNewProject = true
                    } label: {
                        Label("New Project", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewProject) {
                NewProjectView(store: store) { project in
                    selectedProject = project
                }
            }
            .fullScreenCover(item: $selectedProject) { project in
                ProjectDashboardView(project: project, store: store)
            }
            .confirmationDialog(
                "Delete \"\(projectToDelete?.name ?? "")\"?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let p = projectToDelete { store.delete(p) }
                }
            } message: {
                Text("This cannot be undone.")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.grid.3x3.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tertiary)
            Text("No Projects Yet")
                .font(.title2.bold())
            Text("Create your first sprite pack to get started.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("New Project") { showingNewProject = true }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
