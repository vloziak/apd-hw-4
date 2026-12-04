import Foundation

nonisolated final class FavoritesStore {
    static let didChangeNotification = Notification.Name("FavoritesStore.didChange")

    private let fileURL: URL
    private(set) var cats: [Cat] = []

    static var defaultFileURL: URL {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return directory.appendingPathComponent("favorites.json")
    }

    init(fileURL: URL = FavoritesStore.defaultFileURL) {
        self.fileURL = fileURL
        cats = Self.load(from: fileURL)
    }

    func contains(id: String) -> Bool {
        cats.contains { $0.id == id }
    }

    func add(_ cat: Cat) {
        guard !contains(id: cat.id) else { return }
        cats.append(cat)
        saveAndNotify()
    }

    func remove(id: String) {
        guard contains(id: id) else { return }
        cats.removeAll { $0.id == id }
        saveAndNotify()
    }

    func removeAll() {
        cats = []
        saveAndNotify()
    }

    private static func load(from url: URL) -> [Cat] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Cat].self, from: data)) ?? []
    }

    private func saveAndNotify() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(cats)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("FavoritesStore: failed to save favorites: \(error)")
        }
        NotificationCenter.default.post(name: Self.didChangeNotification, object: self)
    }
}
