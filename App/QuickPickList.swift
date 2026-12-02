// Gün hücresindeki artıya tıklayınca açılan hızlı seçim listesi.
// Üstte projeler (tıklayınca o güne projenin kendisi eklenir), altında son işler (aynısı o güne de eklenir).
// Arama alanına yazınca liste süzülür; Enter yazılanı yeni iş olarak ekler.

import SwiftUI

struct QuickPickList: View {
    let day: Date
    /// Bir şey eklenince listeyi kapatmak için çağrılır.
    let onFinish: () -> Void

    @EnvironmentObject private var model: PlanModel
    @State private var searchText = ""
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            searchField
            Rectangle()
                .fill(Theme.line)
                .frame(height: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    projectSection
                    suggestionSection
                    emptyMessage
                }
                .padding(8)
            }
            .frame(maxHeight: 340)
        }
        .frame(width: 270)
        .foregroundStyle(Theme.text)
        .background(Theme.background)
        .onAppear { isSearchFocused = true }
    }

    // MARK: - Arama

    private var searchField: some View {
        TextField("", text: $searchText,
                  prompt: Text("Search or type a new task…").foregroundStyle(Theme.dimText))
            .textFieldStyle(.plain)
            .font(.system(size: 13))
            .focused($isSearchFocused)
            .onSubmit(addTypedTask)
            .padding(12)
    }

    private func matchesSearch(_ text: String) -> Bool {
        if searchText.isEmpty { return true }
        return text.localizedCaseInsensitiveContains(searchText)
    }

    /// Enter: yazılan ad, üst bardaki "Yeni işler" projesiyle yeni iş olur (satırdaki hızlı eklemeyle aynı).
    private func addTypedTask() {
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty { return }
        model.addTask(title: searchText, projectID: model.activeProjectID, onDays: [day])
        onFinish()
    }

    // MARK: - Projeler

    private var matchingProjects: [Project] {
        model.plan.projects.filter { project in matchesSearch(project.name) }
    }

    @ViewBuilder
    private var projectSection: some View {
        if !matchingProjects.isEmpty {
            sectionTitle("Projects")
            ForEach(matchingProjects) { project in
                QuickPickRow(title: project.name,
                             color: Color(hex: project.colorHex),
                             isAlreadyOnDay: isProjectOnDay(project)) {
                    model.addTask(title: "", projectID: project.id, onDays: [day])
                    onFinish()
                }
            }
        }
    }

    private func isProjectOnDay(_ project: Project) -> Bool {
        model.tasks(on: day).contains { task in task.title.isEmpty && task.projectID == project.id }
    }

    // MARK: - Son işler

    private var matchingSuggestions: [PlanTask] {
        let recentTasks = model.plan.recentTaskSuggestions(limit: 50)
        let matching = recentTasks.filter { task in matchesSearch(task.title) }
        return Array(matching.prefix(6))
    }

    @ViewBuilder
    private var suggestionSection: some View {
        if !matchingSuggestions.isEmpty {
            sectionTitle("Recent tasks")
            ForEach(matchingSuggestions) { task in
                QuickPickRow(title: task.title,
                             color: model.plan.color(for: task),
                             isAlreadyOnDay: isTaskOnDay(task)) {
                    model.addTask(title: task.title, projectID: task.projectID, onDays: [day])
                    onFinish()
                }
            }
        }
    }

    private func isTaskOnDay(_ suggestion: PlanTask) -> Bool {
        model.tasks(on: day).contains { task in
            task.title == suggestion.title && task.projectID == suggestion.projectID
        }
    }

    // MARK: - Yardımcılar

    @ViewBuilder
    private var emptyMessage: some View {
        if matchingProjects.isEmpty && matchingSuggestions.isEmpty {
            Text(searchText.isEmpty ? "No projects or tasks yet." : "Press Enter to add \"\(searchText)\".")
                .font(.system(size: 11))
                .foregroundStyle(Theme.dimText)
                .padding(6)
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(Theme.uppercase(title))
            .font(.system(size: 10, weight: .bold))
            .tracking(1.2)
            .foregroundStyle(Theme.dimText)
            .padding(.horizontal, 6)
            .padding(.top, 6)
            .padding(.bottom, 2)
    }
}

/// Listedeki tek satır: renk karesi ve ad. Üstüne gelince hafifçe aydınlanır.
/// O günde zaten varsa soluk görünür, tik işareti taşır ve tıklanamaz.
private struct QuickPickRow: View {
    let title: String
    let color: Color
    let isAlreadyOnDay: Bool
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(width: 10, height: 10)
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: 0)
                if isAlreadyOnDay {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 4).fill(Theme.text.opacity(isHovered ? 0.08 : 0)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isAlreadyOnDay)
        .opacity(isAlreadyOnDay ? 0.45 : 1)
        .onHover { hovering in isHovered = hovering }
        .help(isAlreadyOnDay ? "Already on this day" : "Add to this day")
    }
}
