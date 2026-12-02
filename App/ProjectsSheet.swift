// Projeleri yönetme penceresi: ekle, adını değiştir, rengini seç, sil.

import SwiftUI

struct ProjectsSheet: View {
    @EnvironmentObject private var model: PlanModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Projects")
                .font(.title2.bold())
            List {
                ForEach(model.plan.projects) { project in
                    ProjectRow(project: project)
                }
            }
            .frame(minHeight: 260)
            HStack {
                Button {
                    model.addProject()
                } label: {
                    Label("Add project", systemImage: "plus")
                }
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(18)
        .frame(width: 420)
    }
}

private struct ProjectRow: View {
    let project: Project

    @EnvironmentObject private var model: PlanModel

    var body: some View {
        HStack(spacing: 10) {
            colorMenu
            TextField("Project name", text: nameBinding)
                .textFieldStyle(.plain)
            Spacer()
            Button(role: .destructive) {
                model.deleteProject(projectID: project.id)
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .help("Delete project (its tasks stay, without a project)")
        }
        .padding(.vertical, 3)
    }

    private var nameBinding: Binding<String> {
        Binding(
            get: { project.name },
            set: { newName in
                var editedProject = project
                editedProject.name = newName
                model.updateProject(editedProject)
            }
        )
    }

    private var colorMenu: some View {
        Menu {
            ForEach(PlanData.colorPalette, id: \.self) { hex in
                Button {
                    var editedProject = project
                    editedProject.colorHex = hex
                    model.updateProject(editedProject)
                } label: {
                    Label(hex, systemImage: "circle.fill")
                }
            }
        } label: {
            Circle()
                .fill(Color(hex: project.colorHex))
                .frame(width: 14, height: 14)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
    }
}
