import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: ExperienceStore
    @State private var showingResetConfirmation = false

    var body: some View {
        NavigationStack {
            TabView {
                DashboardView()
                    .tabItem {
                        Label("概要", systemImage: "gauge.with.dots.needle.67percent")
                    }

                ExperienceMapView()
                    .tabItem {
                        Label("地図", systemImage: "map")
                    }

                PrefectureListView()
                    .tabItem {
                        Label("入力", systemImage: "checklist")
                    }
            }
            .navigationTitle("経県メモ")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        showingResetConfirmation = true
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .accessibilityLabel("リセット")
                }
            }
            .confirmationDialog("すべての入力をリセットしますか？", isPresented: $showingResetConfirmation, titleVisibility: .visible) {
                Button("リセット", role: .destructive) {
                    store.reset()
                }
                Button("キャンセル", role: .cancel) {}
            }
        }
    }
}

private struct DashboardView: View {
    @EnvironmentObject private var store: ExperienceStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ScoreHeader(score: store.totalScore, visitedCount: store.visitedCount)
                LevelBreakdown()
                RegionBreakdown()
                LegendView()
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct ScoreHeader: View {
    let score: Int
    let visitedCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("現在のスコア")
                .font(.headline)
                .foregroundStyle(.secondary)

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("\(score)")
                    .font(.system(size: 68, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text("/ 235")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: Double(score), total: 235)
                .tint(.red)

            Text("経験あり \(visitedCount) / 47 都道府県")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct LevelBreakdown: View {
    @EnvironmentObject private var store: ExperienceStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("経験レベル")

            ForEach(ExperienceLevel.allCases.reversed()) { level in
                HStack(spacing: 12) {
                    Image(systemName: level.symbolName)
                        .font(.title3)
                        .foregroundStyle(level.color)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(level.title)
                            .font(.body.weight(.semibold))
                        Text(level.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("\(store.count(for: level))")
                        .font(.headline.monospacedDigit())
                        .frame(minWidth: 28, alignment: .trailing)
                }
                .padding(.vertical, 6)
            }
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct RegionBreakdown: View {
    @EnvironmentObject private var store: ExperienceStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("地方別スコア")

            ForEach(Prefecture.regions, id: \.self) { region in
                let prefectures = Prefecture.all.filter { $0.region == region }
                let maxScore = max(prefectures.count * ExperienceLevel.lived.points, 1)
                let score = store.score(for: region)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(region)
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("\(score) / \(maxScore)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    ProgressView(value: Double(score), total: Double(maxScore))
                        .tint(.orange)
                }
            }
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct ExperienceMapView: View {
    @EnvironmentObject private var store: ExperienceStore
    @State private var selectedPrefecture: Prefecture?

    private let rows = 16
    private let columns = 9

    var body: some View {
        ScrollView([.vertical, .horizontal]) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(spacing: 5) {
                    ForEach(0..<rows, id: \.self) { row in
                        HStack(spacing: 5) {
                            ForEach(0..<columns, id: \.self) { column in
                                let position = TilePosition(row: row, column: column)
                                if let prefecture = Prefecture.byTile[position] {
                                    PrefectureTile(prefecture: prefecture, level: store.level(for: prefecture)) {
                                        selectedPrefecture = prefecture
                                    }
                                } else {
                                    Color.clear
                                        .frame(width: 42, height: 42)
                                }
                            }
                        }
                    }
                }
                .padding(12)
                .background(.background, in: RoundedRectangle(cornerRadius: 8))

                LegendView()
                    .frame(maxWidth: 420)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .sheet(item: $selectedPrefecture) { prefecture in
            PrefectureEditor(prefecture: prefecture)
                .presentationDetents([.medium])
        }
    }
}

private struct PrefectureTile: View {
    let prefecture: Prefecture
    let level: ExperienceLevel
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(prefecture.shortName)
                    .font(.caption2.weight(.bold))
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text("\(level.points)")
                    .font(.caption2.monospacedDigit())
                    .opacity(level == .untouched ? 0.55 : 0.9)
            }
            .foregroundStyle(level.foregroundColor)
            .frame(width: 42, height: 42)
            .background(level.color, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.white.opacity(0.72), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(prefecture.name)、\(level.title)")
    }
}

private struct PrefectureListView: View {
    @EnvironmentObject private var store: ExperienceStore
    @State private var searchText = ""

    private var filteredPrefectures: [Prefecture] {
        guard !searchText.isEmpty else { return Prefecture.all }
        return Prefecture.all.filter {
            $0.name.localizedStandardContains(searchText) ||
            $0.region.localizedStandardContains(searchText)
        }
    }

    var body: some View {
        List {
            ForEach(Prefecture.regions, id: \.self) { region in
                let prefectures = filteredPrefectures.filter { $0.region == region }
                if !prefectures.isEmpty {
                    Section(region) {
                        ForEach(prefectures) { prefecture in
                            PrefectureRow(prefecture: prefecture, level: store.level(for: prefecture))
                        }
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "都道府県・地方で検索")
    }
}

private struct PrefectureRow: View {
    @EnvironmentObject private var store: ExperienceStore
    let prefecture: Prefecture
    let level: ExperienceLevel

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(level.color)
                .frame(width: 14, height: 14)

            VStack(alignment: .leading, spacing: 2) {
                Text(prefecture.name)
                    .font(.body.weight(.semibold))
                Text(level.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Menu {
                ForEach(ExperienceLevel.allCases.reversed()) { newLevel in
                    Button {
                        store.set(newLevel, for: prefecture)
                    } label: {
                        Label("\(newLevel.title) \(newLevel.points)点", systemImage: newLevel.symbolName)
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(level.title)
                        .font(.subheadline.weight(.semibold))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2.weight(.bold))
                }
                .foregroundStyle(level == .untouched ? .secondary : level.color)
                .frame(minWidth: 78, alignment: .trailing)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            store.cycle(prefecture)
        }
    }
}

private struct PrefectureEditor: View {
    @EnvironmentObject private var store: ExperienceStore
    @Environment(\.dismiss) private var dismiss
    let prefecture: Prefecture

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(ExperienceLevel.allCases.reversed()) { level in
                        Button {
                            store.set(level, for: prefecture)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: level.symbolName)
                                    .font(.title3)
                                    .foregroundStyle(level.color)
                                    .frame(width: 28)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(level.title)  \(level.points)点")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text(level.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                if store.level(for: prefecture) == level {
                                    Image(systemName: "checkmark")
                                        .font(.headline)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(prefecture.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct LegendView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle("凡例")

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 10)], alignment: .leading, spacing: 10) {
                ForEach(ExperienceLevel.allCases.reversed()) { level in
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(level.color)
                            .frame(width: 22, height: 22)
                        Text("\(level.title) \(level.points)")
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct SectionTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.headline)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ContentView()
        .environmentObject(ExperienceStore())
}
