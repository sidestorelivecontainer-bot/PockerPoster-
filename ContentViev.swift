import SwiftUI
import UIKit

private enum AppTab: String, CaseIterable {
    case home = "Главная"
    case explore = "Исследуйте"
}

private enum CategoryMode: String, CaseIterable {
    case custom = "Кастом"
    case apple = "Apple"
}

struct ContentView: View {
    @EnvironmentObject private var engine: EscapeEngine
    @State private var currentTab: AppTab = .home
    @State private var categoryMode: CategoryMode = .custom
    @State private var searchQuery: String = ""

    private let screenBg = Color(red: 0.97, green: 0.97, blue: 0.98)
    private let cardBg = Color.white
    private let blueTint = Color(red: 0.04, green: 0.48, blue: 0.99)
    private let greenBg = Color(red: 0.85, green: 0.97, blue: 0.87)
    private let greenText = Color(red: 0.14, green: 0.65, blue: 0.28)
    private let redBg = Color(red: 0.99, green: 0.87, blue: 0.87)
    private let redText = Color(red: 0.92, green: 0.24, blue: 0.21)

    var body: some View {
        ZStack {
            screenBg.ignoresSafeArea()

            if engine.isMinimized {
                minimizedBar
            } else {
                VStack(spacing: 0) {
                    if currentTab == .home {
                        homeView
                    } else {
                        exploreView
                    }
                    bottomBar
                }
            }
        }
        .sheet(isPresented: $engine.showShareSheet) {
            if let img = engine.currentImage {
                ShareSheetView(items: [img])
            }
        }
        .sheet(isPresented: $engine.showSettingsSheet) {
            settingsModal
        }
    }

    private var homeView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Button {
                        currentTab = .explore
                    } label: {
                        Image(systemName: "safari")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(blueTint)
                    }

                    Spacer()

                    Button {
                        engine.showSettingsSheet = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(blueTint)
                    }
                }
                .padding(.top, 6)

                Text("Pocket Poster")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.black)

                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("iOS 27 • \(engine.statusText) • \(engine.containerSizeText)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Button {
                    engine.applyWallpaper()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "doc.badge.plus")
                            .font(.system(size: 20, weight: .semibold))
                        Text("Применить обои")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundStyle(greenText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(greenBg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(cardBg, lineWidth: 2)
                    )
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        Image(systemName: "hammer.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("ДЕЙСТВИЯ")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        engine.resetWallpapersAndCollections()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.counterclockwise.circle")
                                .font(.system(size: 20, weight: .semibold))
                            Text("Сбросить коллекции")
                                .font(.system(size: 17, weight: .semibold))
                        }
                        .foregroundStyle(redText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(redBg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(cardBg, lineWidth: 2)
                        )
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("АКТИВНЫЙ ПОСТЕР")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(engine.activeEntry.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.black)
                    }

                    HStack(spacing: 14) {
                        ZStack {
                            if let img = engine.currentImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Color.black
                                Text("Пусто")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                        }
                        .frame(width: 78, height: 136)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                        VStack(alignment: .leading, spacing: 8) {
                            Text(engine.activeEntry.subtitle)
                                .font(.footnote)
                                .foregroundStyle(.secondary)

                            Button {
                                currentTab = .explore
                            } label: {
                                Text("Открыть исследования Cowabunga")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(blueTint, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(cardBg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
    }

    private var exploreView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Spacer()
                Button {
                    Task { await engine.syncCowabungaCatalog() }
                } label: {
                    Image(systemName: engine.isSyncing ? "arrow.clockwise.circle.fill" : "line.3.horizontal.decrease.circle")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(blueTint)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            HStack {
                Text("Исследуйте")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(.black)
                Spacer()
                Button("Cowabunga") {
                    engine.openCowabungaInSafari()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(blueTint)
            }
            .padding(.horizontal, 18)

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Поиск в Cowabunga", text: $searchQuery)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !searchQuery.isEmpty {
                    Button {
                        searchQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(11)
            .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 18)

            Picker("Категория", selection: $categoryMode) {
                ForEach(CategoryMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 18)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(filteredEntries) { item in
                        let isDownloaded = engine.downloadedIDs.contains(item.id)
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                Image(uiImage: engine.generateImage(for: item))
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 54, height: 92)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("COWABUNGA • \(item.category.uppercased())")
                                            .font(.caption2.bold())
                                            .foregroundStyle(blueTint)
                                        Spacer()
                                        if isDownloaded {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(.green)
                                        }
                                    }

                                    Text(item.title)
                                        .font(.headline)
                                        .foregroundStyle(.black)

                                    Text(item.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }

                            HStack(spacing: 10) {
                                Button {
                                    engine.downloadEntry(item)
                                } label: {
                                    Text(isDownloaded ? "Скачано" : "Скачать")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.black)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }

                                Button {
                                    engine.downloadAndApplyEntry(item)
                                } label: {
                                    Text("Скачать и применить")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(blueTint, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                            }
                        }
                        .padding(12)
                        .background(cardBg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 16)
            }
        }
    }

    private var filteredEntries: [PosterEntry] {
        engine.entries.filter { entry in
            let matchesMode = entry.category == categoryMode.rawValue
            let matchesText = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || entry.title.localizedCaseInsensitiveContains(searchQuery)
                || entry.subtitle.localizedCaseInsensitiveContains(searchQuery)
            return matchesMode && matchesText
        }
    }

    private var settingsModal: some View {
        NavigationStack {
            List {
                Section("Обои и коллекции") {
                    Button(role: .destructive) {
                        engine.resetWallpapersAndCollections()
                        engine.showSettingsSheet = false
                    } label: {
                        Label("Сбросить обои и коллекции", systemImage: "trash")
                    }

                    Button {
                        engine.renderPoster(for: engine.activeEntry)
                        engine.showSettingsSheet = false
                    } label: {
                        Label("Пересоздать активный постер", systemImage: "arrow.clockwise")
                    }
                }

                Section("EscapeEngine (без App Hash)") {
                    Toggle("Сворачивать при применении", isOn: $engine.autoMinimize)
                    LabeledContent("Источник исследований", value: "cowabunga.app")
                    LabeledContent("Контейнер", value: engine.containerSizeText)
                }
            }
            .navigationTitle("Настройки")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") {
                        engine.showSettingsSheet = false
                    }
                }
            }
        }
    }

    private var bottomBar: some View {
        HStack {
            bottomTabButton(title: "Главная", systemImage: "house.fill", tab: .home)
            Spacer()
            bottomTabButton(title: "Исследуйте", systemImage: "safari.fill", tab: .explore)
        }
        .padding(.horizontal, 56)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(Color(red: 0.94, green: 0.94, blue: 0.96))
        .overlay(Divider(), alignment: .top)
    }

    private func bottomTabButton(title: String, systemImage: String, tab: AppTab) -> some View {
        let active = currentTab == tab
        return Button {
            currentTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .semibold))
                Text(title)
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(active ? blueTint : Color(.systemGray))
        }
    }

    private var minimizedBar: some View {
        VStack {
            Spacer()
            HStack(spacing: 12) {
                if let img = engine.currentImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 34, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Pocket Poster свёрнут")
                        .font(.subheadline.bold())
                        .foregroundStyle(.black)
                    Text(engine.statusText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    engine.showShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(.white)
                        .padding(9)
                        .background(blueTint, in: Circle())
                }

                Button {
                    engine.restore()
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .foregroundStyle(.black)
                        .padding(9)
                        .background(Color(.systemGray5), in: Circle())
                }
            }
            .padding(12)
            .background(cardBg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color(.systemGray4), lineWidth: 1))
            .padding()
        }
    }
}

private struct ShareSheetView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
