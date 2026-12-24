import Foundation

enum ThreadColor: String, Codable, CaseIterable, Identifiable {
    case berry, peach, leaf, honey, plum, sky
    var id: String { rawValue }
    var name: String { rawValue.capitalized }
    var symbol: String {
        switch self { case .berry: "×"; case .peach: "○"; case .leaf: "+"; case .honey: "◇"; case .plum: "■"; case .sky: "△" }
    }
    var hex: UInt32 {
        switch self { case .berry: 0xA72E58; case .peach: 0xE49883; case .leaf: 0x52785C; case .honey: 0xD6A442; case .plum: 0x59344F; case .sky: 0x6B91B2 }
    }
}
struct Stitch: Codable, Equatable { var color: ThreadColor; var finished = false }
struct WorkNote: Codable, Identifiable, Equatable {
    var id = UUID(); var date = Date(); var text: String
}
struct NeedleProject: Codable, Identifiable, Equatable {
    var id = UUID(); var name: String; var size: Int; var created = Date(); var updated = Date()
    var cells: [Stitch?]; var notes: [WorkNote] = []
    init(name: String, size: Int) { self.name = name; self.size = size; self.cells = Array(repeating: nil, count: size * size) }
    var stitchCount: Int { cells.compactMap { $0 }.count }
    var doneCount: Int { cells.compactMap { $0 }.filter(\.finished).count }
    var remaining: Int { stitchCount - doneCount }
    var percent: Int { stitchCount == 0 ? 0 : Int(Double(doneCount) / Double(stitchCount) * 100) }
    var isFinished: Bool { stitchCount > 0 && remaining == 0 }
    func rowCounts(_ row: Int) -> (done: Int, total: Int) {
        guard (0..<size).contains(row) else { return (0,0) }
        let stitches = cells[(row*size)..<((row+1)*size)].compactMap { $0 }
        return (stitches.filter(\.finished).count, stitches.count)
    }
    mutating func paint(_ index: Int, color: ThreadColor?) {
        guard cells.indices.contains(index) else { return }
        if cells[index]?.color == color { return }
        cells[index] = color.map { Stitch(color: $0) }
    }
    mutating func toggle(_ index: Int) {
        guard cells.indices.contains(index), cells[index] != nil else { return }
        cells[index]?.finished.toggle()
    }
    var threadCounts: [(ThreadColor, Int, Int)] {
        ThreadColor.allCases.map { color in
            let stitches = cells.compactMap { $0 }.filter { $0.color == color }
            return (color, stitches.count, stitches.filter(\.finished).count)
        }.filter { $0.1 > 0 }
    }
    var valid: Bool { (4...16).contains(size) && cells.count == size*size && !name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty }
}
enum Badge: String, Codable, CaseIterable, Identifiable {
    case firstHoop, firstStitch, tenStitches, sampler, fieldNotes
    var id: String { rawValue }
    var title: String {
        switch self { case .firstHoop: "First hoop"; case .firstStitch: "First stitch"; case .tenStitches: "Ten stitches"; case .sampler: "Sampler finished"; case .fieldNotes: "Field notes" }
    }
    var detail: String {
        switch self { case .firstHoop: "Create a project"; case .firstStitch: "Mark one stitch complete"; case .tenStitches: "Complete ten current stitches"; case .sampler: "Finish a nonempty chart"; case .fieldNotes: "Save a journal note" }
    }
    var target: Int { self == .tenStitches ? 10 : 1 }
}
struct LibraryState: Codable, Equatable {
    var projects: [NeedleProject] = []; var earned: Set<Badge> = []
    func progress(_ badge: Badge) -> Int {
        let n: Int
        switch badge {
        case .firstHoop: n = projects.count
        case .firstStitch, .tenStitches: n = projects.reduce(0) { $0 + $1.doneCount }
        case .sampler: n = projects.filter(\.isFinished).count
        case .fieldNotes: n = projects.reduce(0) { $0 + $1.notes.count }
        }
        return earned.contains(badge) ? badge.target : min(n, badge.target)
    }
    mutating func award() {
        for badge in Badge.allCases where progress(badge) >= badge.target { earned.insert(badge) }
    }
}
enum Validation {
    static func name(_ input: String) -> String? {
        let text = input.trimmingCharacters(in:.whitespacesAndNewlines)
        return (1...72).contains(text.count) ? text : nil
    }
    static func note(_ input: String) -> String? {
        let text = input.trimmingCharacters(in:.whitespacesAndNewlines)
        return (1...2000).contains(text.count) ? text : nil
    }
}

