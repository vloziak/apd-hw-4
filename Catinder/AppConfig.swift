import Foundation

struct AppConfig {
    let scenario: String?
    let shouldReset: Bool

    init(environment: [String: String] = ProcessInfo.processInfo.environment) {
        scenario = environment["CATINDER_SCENARIO"]
        shouldReset = environment["CATINDER_RESET"] == "1"
    }

    func makeCatService() -> CatService {
        FixtureCatService(failFirst: scenario == "fail-first")
    }
}
