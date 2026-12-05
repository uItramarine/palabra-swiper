import UIKit
import XCTest

final class AppearanceTests: XCTestCase {
    @MainActor
    func testThemeChangesImmediatelyAndSurvivesRelaunch() {
        let app = XCUIApplication()
        let device = XCUIDevice.shared
        let original = device.appearance
        defer { device.appearance = original }
        device.appearance = .light
        app.launch()
        app.buttons["Налаштування"].tap()
        let done = app.buttons["Готово"]
        app.buttons["Темна"].tap()
        assertBackground(app, dark: true)
        done.tap()
        assertBackground(app, dark: true)
        app.terminate()
        app.launch()
        assertBackground(app, dark: true)
        app.buttons["Налаштування"].tap()
        app.buttons["Світла"].tap()
        assertBackground(app, dark: false)
        device.appearance = .dark
        assertBackground(app, dark: false)
        app.buttons["Як у системі"].tap()
        assertBackground(app, dark: true)
        device.appearance = .light
        assertBackground(app, dark: false)
    }

    @MainActor
    private func assertBackground(
        _ app: XCUIApplication, dark: Bool, file: StaticString = #filePath, line: UInt = #line
    ) {
        let matches = NSPredicate { _, _ in
            guard let image = app.screenshot().image.cgImage,
                let patch = image.cropping(
                    to: CGRect(x: image.width / 2, y: image.height * 4 / 5, width: 1, height: 1)),
                let context = CGContext(
                    data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 1,
                    space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0),
                let pixel = context.data
            else { return false }
            context.draw(patch, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            return (pixel.load(as: UInt8.self) < 128) == dark
        }
        let visible = XCTNSPredicateExpectation(predicate: matches, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [visible], timeout: 5), .completed, file: file, line: line)
    }
}
