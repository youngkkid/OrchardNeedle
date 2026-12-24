import Foundation
struct JSONLibrary {
    let url: URL
    static var standard: JSONLibrary {
        JSONLibrary(url: URL.applicationSupportDirectory.appending(path:"OrchardNeedle", directoryHint:.isDirectory).appending(path:"library.json"))
    }
    func load() throws -> LibraryState {
        guard FileManager.default.fileExists(atPath:url.path) else { return LibraryState() }
        let data = try Data(contentsOf:url)
        let state = try JSONDecoder().decode(LibraryState.self, from:data)
        guard state.projects.allSatisfy(\.valid) else { throw CocoaError(.fileReadCorruptFile) }
        return state
    }
    func save(_ state: LibraryState) throws {
        try FileManager.default.createDirectory(at:url.deletingLastPathComponent(), withIntermediateDirectories:true)
        try JSONEncoder().encode(state).write(to:url, options:.atomic)
    }
}

