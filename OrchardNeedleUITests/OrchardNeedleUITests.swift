import XCTest
final class OrchardNeedleUITests:XCTestCase {
    func testJourney() {
        let app=XCUIApplication();app.launch()
        if app.buttons["Continue"].waitForExistence(timeout:4){app.buttons["Continue"].tap();app.buttons["Open my studio"].tap()}
        let name="Berry "+UUID().uuidString.prefix(5)
        XCTAssertTrue(app.buttons["newProject"].waitForExistence(timeout:5));app.buttons["newProject"].tap()
        app.buttons["projectSave"].tap();XCTAssertTrue(app.alerts.firstMatch.waitForExistence(timeout:3));app.alerts.buttons["OK"].tap()
        app.textFields["projectName"].tap();app.textFields["projectName"].typeText(String(name));app.buttons["projectSave"].tap()
        let project=app.buttons["project-\(name)"];XCTAssertTrue(project.waitForExistence(timeout:4));project.tap()
        let chart=app.buttons.containing(.staticText,identifier:"Chart & stitch").firstMatch
        if chart.exists {chart.tap()}else{app.staticTexts["Chart & stitch"].tap()}
        XCTAssertTrue(app.buttons["cell-0"].waitForExistence(timeout:4))
        app.buttons["cell-0"].tap();app.buttons["cell-1"].tap()
        app.buttons["Work"].tap();app.buttons["cell-0"].tap()
        XCTAssertEqual(app.staticTexts["chartProgress"].label,"1/2 stitched")
        let shot=XCTAttachment(screenshot:XCUIScreen.main.screenshot());shot.name="Chart work";shot.lifetime = .keepAlways;add(shot)
        app.navigationBars.buttons.firstMatch.tap()
        app.staticTexts["Journal"].tap()
        app.buttons["New note"].tap();app.textViews["noteText"].tap();app.textViews["noteText"].typeText("Morning stitching")
        let done=app.buttons["Done typing"]
        XCTAssertTrue(done.waitForExistence(timeout:4))
        XCTAssertTrue(done.isEnabled)
        if !done.isHittable { app.swipeDown() }
        XCTAssertTrue(done.isHittable)
        let keyboardShot=XCTAttachment(screenshot:XCUIScreen.main.screenshot());keyboardShot.name="Note keyboard and Done";keyboardShot.lifetime = .keepAlways;add(keyboardShot)
        done.tap()
        app.buttons["noteSave"].tap()
        XCTAssertTrue(app.staticTexts["Morning stitching"].waitForExistence(timeout:4))
        app.terminate();app.launch();XCTAssertTrue(project.waitForExistence(timeout:5));project.tap()
        app.staticTexts["Chart & stitch"].tap();XCTAssertEqual(app.staticTexts["chartProgress"].label,"1/2 stitched")
        app.navigationBars.buttons.firstMatch.tap();app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Achievements"].tap();XCTAssertTrue(app.staticTexts["Achievements"].waitForExistence(timeout:4))
    }
}

