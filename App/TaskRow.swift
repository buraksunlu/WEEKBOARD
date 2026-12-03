// Tablodaki tek bir iş satırı: proje renginde kare onay kutusu ve tek satırlık başlık.
// Not varsa sağda küçük bir işaret durur (üstüne gelince not görünür).
// Satıra tıklayınca düzenleme penceresi açılır; sağ tıkta "Yay" ve silme var; satır başka güne sürüklenebilir.

import SwiftUI

struct TaskRow: View {
    let task: PlanTask

    @EnvironmentObject private var model: PlanModel
    @State private var isEditing = false

    private var projectColor: Color { model.plan.color(for: task) }
    private var project: Project? { model.plan.project(withID: task.projectID) }

    var body: some View {
        // Spacing is 4 because the done button carries 4 pt of extra click area on its right.
        HStack(spacing: 4) {
            doneButton
            title
            Spacer(minLength: 0)
            markers
        }
        .frame(maxHeight: .infinity)
        .contentShape(Rectangle())
        .help(project?.name ?? "No project")
        .onTapGesture { isEditing = true }
        .popover(isPresented: $isEditing, arrowEdge: .trailing) {
            TaskEditor(taskID: task.id)
                .environmentObject(model)
        }
        .draggable(task.id.uuidString)
        .contextMenu { contextMenuItems }
    }

    private var title: some View {
        Text(model.plan.displayTitle(for: task))
            .font(.system(size: 12, weight: .medium))
            .lineLimit(1)
            .truncationMode(.tail)
            .strikethrough(task.isDone)
            .foregroundStyle(task.isDone ? Theme.dimText : Theme.text)
    }

    private var doneButton: some View {
        Button {
            model.toggleDone(taskID: task.id)
        } label: {
            TaskCheckbox(isDone: task.isDone, color: projectColor, size: 11)
                // A wider click area than the 11 pt box, so a slightly missed click does not open the editor.
                .padding(.vertical, 6)
                .padding(.trailing, 4)
                // The empty box is filled with clear, which SwiftUI does not count as clickable;
                // without this, clicks inside it fall through to the row and open the editor.
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Not ve seri işaretleri.
    @ViewBuilder
    private var markers: some View {
        if !task.note.isEmpty {
            Image(systemName: "text.alignleft")
                .font(.system(size: 9))
                .foregroundStyle(Theme.dimText)
                .help(task.note)
        }
        if task.seriesID != nil {
            Image(systemName: "repeat")
                .font(.system(size: 9))
                .foregroundStyle(Theme.dimText)
                .help("This task is spread over several days")
        }
    }

    @ViewBuilder
    private var contextMenuItems: some View {
        Menu("Spread") {
            ForEach(SpreadPreset.allCases) { preset in
                Button(preset.title) {
                    model.spreadTask(taskID: task.id, preset: preset)
                }
            }
        }
        Divider()
        Button("Delete", role: .destructive) {
            model.deleteTask(taskID: task.id)
        }
        if task.seriesID != nil {
            Button("Delete series from this day on", role: .destructive) {
                model.deleteSeriesFromThisDayOn(taskID: task.id)
            }
        }
    }
}
