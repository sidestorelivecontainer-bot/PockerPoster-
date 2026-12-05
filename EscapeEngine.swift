import SwiftUI
import UIKit

@MainActor
final class EscapeEngine: ObservableObject {
    @Published var entries: [PosterEntry] = PocketPosterLibrary.defaults
    @Published var activeEntry: PosterEntry = PocketPosterLibrary.defaults[0]
    @Published var downloadedIDs: Set<String> = []
    @Published var currentImage: UIImage?
    @Published var containerSizeText: String = "0.00 МБ"
    @Published var statusText: String = "EscapeEngine • Без App Hash • iOS 27"
    @Published var isSyncing: Bool = false
    @Published var isMinimized: Bool = false
    @Published var showShareSheet: Bool = false
    @Published var showSettingsSheet: Bool = false
    @Published var autoMinimize: Bool = true

    private let canvasSize = CGSize(width: 1206, height: 2622)

    init() {
        renderPoster(for: activeEntry)
        refreshContainerSize()
        Task {
            await syncCowabungaCatalog()
        }
    }

    // Локальный контейнер приложения — полностью без App Hash
    private func escapeContainerURL() -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("PocketPosterEscape", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    func syncCowabungaCatalog() async {
        isSyncing = true
        defer { isSyncing = false }

        do {
            var request = URLRequest(url: PocketPosterLibrary.cowabungaURL)
            request.timeoutInterval = 8
            request.setValue("PocketPosterEscape/3.2.2 (iOS 27)", forHTTPHeaderField: "User-Agent")

            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode), !data.isEmpty {
                let html = String(decoding: data, as: UTF8.self)
                let siteTitle = parseHTMLTitle(from: html) ?? "Cowabunga"

                var list = PocketPosterLibrary.defaults
                if !list.isEmpty {
                    list[0] = PosterEntry(
                        id: list[0].id,
                        title: "\(siteTitle) • Edge Rim",
                        category: list[0].category,
                        subtitle: list[0].subtitle,
                        edgeColors: list[0].edgeColors,
                        centerSymbol: list[0].centerSymbol,
                        sourceURL: PocketPosterLibrary.cowabungaURL
                    )
                }
                entries = list
                statusText = "Cowabunga синхронизирован"
            } else {
                entries = PocketPosterLibrary.defaults
                statusText = "Cowabunga • базовый каталог"
            }
        } catch {
            entries = PocketPosterLibrary.defaults
            statusText = "Cowabunga офлайн • локальный каталог"
        }
    }

    private func parseHTMLTitle(from html: String) -> String? {
        guard let openRange = html.range(of: "<title>", options: .caseInsensitive),
              let closeRange = html.range(of: "</title>", options: .caseInsensitive, range: openRange.upperBound..<html.endIndex) else {
            return nil
        }
        let raw = html[openRange.upperBound..<closeRange.lowerBound]
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return raw.isEmpty ? nil : String(raw.prefix(26))
    }

    func openCowabungaInSafari() {
        UIApplication.shared.open(PocketPosterLibrary.cowabungaURL)
    }

    func generateImage(for entry: PosterEntry) -> UIImage {
        let size = canvasSize
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { ctx in
            let fullRect = CGRect(origin: .zero, size: size)
            UIColor.black.setFill()
            ctx.fill(fullRect)

            let edgeCenters: [CGPoint] = [
                CGPoint(x: size.width * 0.16, y: size.height * 0.22),
                CGPoint(x: size.width * 0.86, y: size.height * 0.30),
                CGPoint(x: size.width * 0.50, y: size.height * 0.88)
            ]

            for (index, color) in entry.edgeColors.enumerated() {
                let center = edgeCenters[index % edgeCenters.count]
                let radius = size.width * 0.54
                let uiColor = UIColor(color)

                if let gradient = CGGradient(
                    colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: [
                        uiColor.withAlphaComponent(0.55).cgColor,
                        UIColor.clear.cgColor
                    ] as CFArray,
                    locations: [0.0, 1.0]
                ) {
                    ctx.cgContext.drawRadialGradient(
                        gradient,
                        startCenter: center,
                        startRadius: 6,
                        endCenter: center,
                        endRadius: radius,
                        options: .drawsAfterEndLocation
                    )
                }
            }

            // Чистый белый символ по центру без лишних бликов
            let config = UIImage.SymbolConfiguration(pointSize: 215, weight: .semibold)
            if let symbol = UIImage(systemName: entry.centerSymbol, withConfiguration: config)?
                .withTintColor(.white, renderingMode: .alwaysOriginal) {
                let targetRect = CGRect(
                    x: (size.width - symbol.size.width) / 2,
                    y: (size.height - symbol.size.height) / 2,
                    width: symbol.size.width,
                    height: symbol.size.height
                )
                symbol.draw(in: targetRect)
            }
        }
    }

    func renderPoster(for entry: PosterEntry) {
        activeEntry = entry
        let img = generateImage(for: entry)
        currentImage = img
        saveFile(image: img, name: "active_poster.png")
        refreshContainerSize()
    }

    func downloadEntry(_ entry: PosterEntry) {
        let img = generateImage(for: entry)
        activeEntry = entry
        currentImage = img
        saveFile(image: img, name: "\(entry.id).png")
        saveFile(image: img, name: "active_poster.png")
        downloadedIDs.insert(entry.id)
        refreshContainerSize()
        statusText = "Скачано: \(entry.title)"
    }

    func downloadAndApplyEntry(_ entry: PosterEntry) {
        downloadEntry(entry)
        applyWallpaper()
    }

    func applyWallpaper() {
        let img = currentImage ?? generateImage(for: activeEntry)
        currentImage = img
        saveFile(image: img, name: "active_poster.png")
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        refreshContainerSize()
        showShareSheet = true
        statusText = "EscapeEngine: выбери «Использовать как обои»"
        if autoMinimize {
            minimize()
        }
    }

    func resetWallpapersAndCollections() {
        let folder = escapeContainerURL()
        if let urls = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) {
            for url in urls {
                try? FileManager.default.removeItem(at: url)
            }
        }
        downloadedIDs.removeAll()
        currentImage = nil
        refreshContainerSize()
        statusText = "Обои и коллекции сброшены"
    }

    @discardableResult
    private func saveFile(image: UIImage, name: String) -> URL? {
        guard let data = image.pngData() else { return nil }
        let url = escapeContainerURL().appendingPathComponent(name)
        try? data.write(to: url, options: .atomic)
        return url
    }

    func minimize() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isMinimized = true
        }
    }

    func restore() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isMinimized = false
        }
    }

    func refreshContainerSize() {
        let folder = escapeContainerURL()
        let enumerator = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.fileSizeKey])
        var bytes: Int64 = 0
        while let fileURL = enumerator?.nextObject() as? URL {
            if let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey]), let size = values.fileSize {
                bytes += Int64(size)
            }
        }
        containerSizeText = String(format: "%.2f МБ", Double(bytes) / (1024 * 1024))
    }
}
