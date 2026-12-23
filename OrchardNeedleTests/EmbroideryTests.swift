import XCTest
@testable import OrchardNeedle
final class EmbroideryTests:XCTestCase {
    func testCountsAndRepaint() {
        var p=NeedleProject(name:"Sample",size:4)
        p.toggle(0); XCTAssertEqual(p.doneCount,0)
        p.paint(0,color:.berry);p.paint(1,color:.leaf)
        p.toggle(0); XCTAssertEqual(p.percent,50); XCTAssertEqual(p.rowCounts(0).done,1)
        p.paint(0,color:.berry); XCTAssertEqual(p.doneCount,1)
        p.paint(0,color:.plum); XCTAssertEqual(p.doneCount,0)
        p.toggle(0);p.toggle(1); XCTAssertTrue(p.isFinished)
        p.paint(0,color:nil); XCTAssertEqual(p.stitchCount,1); XCTAssertEqual(p.doneCount,1)
        p.paint(1,color:nil); XCTAssertEqual(p.percent,0); XCTAssertFalse(p.isFinished)
    }
    func testValidationAndBounds() {
        XCTAssertNil(Validation.name("  ")); XCTAssertNil(Validation.name(String(repeating:"a",count:73)))
        XCTAssertEqual(Validation.name("  Berry  "),"Berry"); XCTAssertNil(Validation.note("  "))
        var p=NeedleProject(name:"Chart",size:4);p.paint(16,color:.berry);p.toggle(-1)
        XCTAssertEqual(p.stitchCount,0); XCTAssertEqual(p.rowCounts(4).total,0)
    }
    func testAchievementRetention() {
        var state=LibraryState(); state.projects.append(NeedleProject(name:"ABC",size:4));state.award()
        XCTAssertTrue(state.earned.contains(.firstHoop))
        for i in 0..<10 {state.projects[0].paint(i,color:.berry);state.projects[0].toggle(i)}
        state.award(); XCTAssertTrue(state.earned.contains(.tenStitches)); XCTAssertTrue(state.earned.contains(.sampler))
        state.projects.removeAll();state.award();XCTAssertEqual(state.progress(.tenStitches),10)
    }
    func testStorageRoundTrip() throws {
        let location=URL.temporaryDirectory.appending(path:UUID().uuidString).appending(path:"library.json")
        let storage=JSONLibrary(url:location)
        defer { try? FileManager.default.removeItem(at:location.deletingLastPathComponent()) }
        var state=LibraryState(); var p=NeedleProject(name:"Notes",size:8);p.paint(3,color:.sky);p.toggle(3);p.notes.append(WorkNote(text:"One"))
        state.projects.append(p);state.award();try storage.save(state);XCTAssertEqual(try storage.load(),state)
    }
    @MainActor func testStudioCRUD() {
        let location=URL.temporaryDirectory.appending(path:UUID().uuidString).appending(path:"library.json")
        let storage=JSONLibrary(url:location);defer {try? FileManager.default.removeItem(at:location.deletingLastPathComponent())}
        let vm=NeedleStudio(storage:storage);XCTAssertTrue(vm.create(name:"Original",size:8));let id=vm.state.projects[0].id
        XCTAssertTrue(vm.rename(id,name:"Revised"));XCTAssertTrue(vm.paint(id,index:1,color:.sky));XCTAssertTrue(vm.toggle(id,index:1))
        XCTAssertTrue(vm.saveNote(id,noteID:nil,text:"Note"));let n=vm.project(id)!.notes[0].id
        XCTAssertTrue(vm.saveNote(id,noteID:n,text:"Revised note"));let reloaded=NeedleStudio(storage:storage)
        XCTAssertEqual(reloaded.project(id)?.name,"Revised");XCTAssertEqual(reloaded.project(id)?.doneCount,1)
        XCTAssertEqual(reloaded.project(id)?.notes.first?.text,"Revised note")
        XCTAssertTrue(reloaded.deleteNote(id,noteID:n)); XCTAssertTrue(reloaded.delete(id));XCTAssertTrue(NeedleStudio(storage:storage).state.projects.isEmpty)
    }
}

