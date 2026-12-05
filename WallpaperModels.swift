import SwiftUI

struct PosterEntry: Identifiable, Hashable {
    let id: String
    let title: String
    let category: String // "Кастом" или "Apple"
    let subtitle: String
    let edgeColors: [Color]
    let centerSymbol: String
    let sourceURL: URL
}

enum PocketPosterLibrary {
    static let cowabungaURL = URL(string: "https://cowabunga.app")!

    static let defaults: [PosterEntry] = [
        PosterEntry(
            id: "cwb-custom-1",
            title: "Cowabunga Edge Rim",
            category: "Кастом",
            subtitle: "Акцент по краям • чистый центр • Escape iOS 27",
            edgeColors: [.indigo, .cyan, .purple],
            centerSymbol: "sparkles",
            sourceURL: URL(string: "https://cowabunga.app")!
        ),
        PosterEntry(
            id: "cwb-custom-2",
            title: "Cobalt Lock Profile",
            category: "Кастом",
            subtitle: "Глубокий синий контур • без лишних эффектов",
            edgeColors: [.blue, .teal, .indigo],
            centerSymbol: "bolt.fill",
            sourceURL: URL(string: "https://cowabunga.app")!
        ),
        PosterEntry(
            id: "cwb-custom-3",
            title: "Sunset Rim Study",
            category: "Кастом",
            subtitle: "Тёплый край • тёмная середина под часы",
            edgeColors: [.orange, .pink, .red],
            centerSymbol: "flame.fill",
            sourceURL: URL(string: "https://cowabunga.app")!
        ),
        PosterEntry(
            id: "cwb-apple-1",
            title: "Apple Minimal Dark",
            category: "Apple",
            subtitle: "Сдержанный профиль в стиле экрана блокировки Apple",
            edgeColors: [.blue, .purple, .cyan],
            centerSymbol: "applelogo",
            sourceURL: URL(string: "https://cowabunga.app")!
        ),
        PosterEntry(
            id: "cwb-apple-2",
            title: "Apple Mint Contrast",
            category: "Apple",
            subtitle: "Мятно-бирюзовый край • чёткая читаемость",
            edgeColors: [.mint, .teal, .blue],
            centerSymbol: "circle.grid.cross",
            sourceURL: URL(string: "https://cowabunga.app")!
        )
    ]
}
