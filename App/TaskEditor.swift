// Tablodaki bir işe tıklayınca açılan düzenleme penceresi.
// Başlık, proje ve not burada değişir (yazdıkça kaydedilir).
// "Yay" bölümünde iş hazır seçeneklerle ya da özel kalıp ve bitiş tarihiyle ileriki günlere kopyalanır.

import SwiftUI

struct TaskEditor: View {
    let taskID: UUID

    @EnvironmentObject private var model: PlanModel
    @State private var draft: PlanTask?
    @State private var customPattern: SpreadPattern = .weekdaysOnly
    @State private var customLastDay = Days.addDays(14, to: Date())
    @State private var spreadResultMessage = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if draft != nil {
                detailsSection
                Divider()
                spreadSection
                Divider()
                deleteButtons
            }
        }
        .padding(16)
        .frame(width: 340)
        .onAppear(perform: loadDraft)
        .onChange(of: draft) { _, editedTask in
            guard let editedTask else { return }
            model.updateTask(editedTask)
        }
    }

    private func loadDraft() {
        draft = model.task(withID: taskID)
        if let startDay = draft.flatMap({ task in Days.date(fromKey: task.dayKey) }) {
            customLastDay = Days.addDays(14, to: startDay)
        }
    }

    /// `draft` isteğe bağlı olduğu için alanlara bağlanabilen kısayol.
    private var draftBinding: Binding<PlanTask> {
        Binding(
            get: { draft ?? PlanTask(title: "", dayKey: "") },
            set: { newValue in draft = newValue }
        )
    }

    // MARK: - Ayrıntılar

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Projeden eklenen işin başlığı boştur; yer tutucu olarak projenin adı görünür.
            TextField("Title", text: draftBinding.title,
                      prompt: Text(model.plan.displayTitle(for: draftBinding.wrappedValue)))
                .textFieldStyle(.plain)
                .font(.title3.weight(.semibold))
            Picker("Project", selection: draftBinding.projectID) {
                Text("No project").tag(UUID?.none)
                ForEach(model.plan.projects) { project in
                    Text(project.name).tag(UUID?.some(project.id))
                }
            }
            Toggle("Done", isOn: draftBinding.isDone)
            Text("Notes")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextEditor(text: draftBinding.note)
                .font(.callout)
                .frame(height: 90)
                .scrollContentBackground(.hidden)
                .padding(4)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.primary.opacity(0.05)))
        }
    }

    // MARK: - Yay

    private var spreadSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Spread")
                .font(.headline)
            presetButtons
            customSpreadRow
            if !spreadResultMessage.isEmpty {
                Text(spreadResultMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var presetButtons: some View {
        let twoColumns = [GridItem(.flexible()), GridItem(.flexible())]
        return LazyVGrid(columns: twoColumns, spacing: 6) {
            ForEach(SpreadPreset.allCases) { preset in
                Button(preset.title) { spread(using: preset) }
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var customSpreadRow: some View {
        HStack(spacing: 6) {
            Picker("", selection: $customPattern) {
                ForEach(SpreadPattern.allCases) { pattern in
                    Text(pattern.title).tag(pattern)
                }
            }
            .labelsHidden()
            .frame(width: 110)
            Text("until:")
                .font(.caption)
            DatePicker("", selection: $customLastDay, displayedComponents: .date)
                .labelsHidden()
                .datePickerStyle(.field)
            Button("Spread") { spreadCustom() }
        }
    }

    private func spread(using preset: SpreadPreset) {
        let addedCount = model.spreadTask(taskID: taskID, preset: preset)
        showSpreadResult(addedCount)
    }

    private func spreadCustom() {
        let addedCount = model.spreadTask(taskID: taskID, pattern: customPattern, through: customLastDay)
        showSpreadResult(addedCount)
    }

    private func showSpreadResult(_ addedCount: Int) {
        // Yayma işi seriye bağlar; taslağı da güncelleyelim ki seri bilgisi kaybolmasın.
        draft = model.task(withID: taskID)
        if addedCount == 0 {
            spreadResultMessage = "No new days to add — the task is already on them."
        } else {
            spreadResultMessage = "Added to \(Days.dayCountText(addedCount))."
        }
    }

    // MARK: - Silme

    private var deleteButtons: some View {
        HStack {
            Button("Delete", role: .destructive) {
                model.deleteTask(taskID: taskID)
            }
            if draft?.seriesID != nil {
                Button("Delete series from this day on", role: .destructive) {
                    model.deleteSeriesFromThisDayOn(taskID: taskID)
                }
            }
        }
    }
}
