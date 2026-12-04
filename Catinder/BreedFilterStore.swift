import Foundation

enum BreedFilter: String, CaseIterable {
    case all
    case tabby
    case siamese

    var breedID: String? {
        self == .all ? nil : rawValue
    }

    var title: String {
        switch self {
        case .all: "All"
        case .tabby: "Tabby"
        case .siamese: "Siamese"
        }
    }
}

nonisolated final class BreedFilterStore {
    private let fileURL: URL
    private(set) var selected: BreedFilter

    static var defaultFileURL: URL {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return directory.appendingPathComponent("breed-filter.txt")
    }

    init(fileURL: URL = BreedFilterStore.defaultFileURL) {
        self.fileURL = fileURL
        let saved = try? String(contentsOf: fileURL, encoding: .utf8)
        selected = saved.flatMap(BreedFilter.init(rawValue:)) ?? .all
    }

    func select(_ filter: BreedFilter) {
        selected = filter
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try filter.rawValue.write(to: fileURL, atomically: true, encoding: .utf8)
        } catch {
            print("BreedFilterStore: failed to save filter: \(error)")
        }
    }

    func reset() {
        select(.all)
    }
}
