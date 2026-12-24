import SwiftUI
@MainActor final class NeedleStudio: ObservableObject {
    @Published private(set) var state = LibraryState()
    @Published var error: String?
    @Published private(set) var available = true
    private let storage: JSONLibrary
    init(storage: JSONLibrary = .standard) {
        self.storage = storage
        do { state = try storage.load() }
        catch { available = false; self.error = "Your project library could not be opened. Existing data has not been changed." }
    }
    func project(_ id: UUID) -> NeedleProject? { state.projects.first { $0.id == id } }
    @discardableResult private func commit(_ edit: (inout LibraryState) -> Void) -> Bool {
        guard available else { error = "Your library is unavailable. Reopen the app to try again."; return false }
        var copy = state; edit(&copy); copy.award()
        do { try storage.save(copy); state = copy; return true }
        catch { self.error = "Couldn't save the change. Your previous work is safe. Try again."; return false }
    }
    @discardableResult func create(name: String,size: Int) -> Bool {
        guard let n = Validation.name(name), (4...16).contains(size) else { return false }
        return commit { $0.projects.append(NeedleProject(name:n,size:size)) }
    }
    private func edit(_ id: UUID, _ action: (inout NeedleProject) -> Void) -> Bool {
        guard let i = state.projects.firstIndex(where: { $0.id == id }) else { return false }
        return commit { action(&$0.projects[i]); $0.projects[i].updated = Date() }
    }
    @discardableResult func rename(_ id: UUID,name: String) -> Bool {
        guard let name = Validation.name(name) else { return false }
        return edit(id) { $0.name = name }
    }
    @discardableResult func paint(_ id: UUID,index:Int,color:ThreadColor?) -> Bool {
        edit(id) { $0.paint(index,color:color) }
    }
    @discardableResult func toggle(_ id: UUID,index:Int) -> Bool {
        edit(id) { $0.toggle(index) }
    }
    @discardableResult func delete(_ id: UUID) -> Bool { commit { $0.projects.removeAll { $0.id == id } } }
    @discardableResult func saveNote(_ id:UUID,noteID:UUID?,text:String) -> Bool {
        guard let value = Validation.note(text) else { return false }
        return edit(id) { p in
            if let noteID, let i = p.notes.firstIndex(where: { $0.id == noteID }) { p.notes[i].text = value }
            else { p.notes.append(WorkNote(text:value)) }
        }
    }
    @discardableResult func deleteNote(_ id:UUID,noteID:UUID) -> Bool { edit(id) { $0.notes.removeAll { $0.id == noteID } } }
    #if DEBUG
    @discardableResult func loadSample() -> Bool {
        if !state.projects.isEmpty { return true }
        return commit { state in
            var p = NeedleProject(name:"Berry sampler",size:8)
            for i in [11,12,13,18,19,20,21,22,26,27,28,29,30,35,36,37,44] { p.paint(i,color:.berry) }
            for i in [3,4,5] { p.paint(i,color:.leaf) }
            p.toggle(11); p.toggle(12); p.notes.append(WorkNote(text:"Start with the center row.")); state.projects.append(p)
        }
    }
    #endif
}

