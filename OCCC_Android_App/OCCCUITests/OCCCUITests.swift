import XCTest

final class OCCCUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - App Launch Tests

    func testAppLaunches() throws {
        // Verify the app launches without crashing
        XCTAssertTrue(app.exists)
    }

    // MARK: - Tab Bar Navigation Tests

    func testTabBarExists() throws {
        // Verify the tab bar exists with expected tabs
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.exists)
    }

    func testHomeTabNavigation() throws {
        let tabBar = app.tabBars.firstMatch
        let homeTab = tabBar.buttons["Home"]

        if homeTab.exists {
            homeTab.tap()
            // Verify we're on the home screen
            XCTAssertTrue(app.navigationBars.firstMatch.exists)
        }
    }

    func testEventsTabNavigation() throws {
        let tabBar = app.tabBars.firstMatch
        let eventsTab = tabBar.buttons["Events"]

        if eventsTab.exists {
            eventsTab.tap()
            // Verify Events navigation bar appears
            let eventsNavBar = app.navigationBars["Events"]
            XCTAssertTrue(eventsNavBar.waitForExistence(timeout: 5))
        }
    }

    func testMapTabNavigation() throws {
        let tabBar = app.tabBars.firstMatch
        let mapTab = tabBar.buttons["Map"]

        if mapTab.exists {
            mapTab.tap()
            // Give time for map to load
            sleep(1)
            XCTAssertTrue(app.navigationBars.firstMatch.exists)
        }
    }

    // MARK: - Events View Tests

    func testEventsViewModeSegmentedControl() throws {
        // Navigate to Events
        let tabBar = app.tabBars.firstMatch
        let eventsTab = tabBar.buttons["Events"]

        guard eventsTab.exists else {
            throw XCTSkip("Events tab not found")
        }

        eventsTab.tap()

        // Look for the segmented control
        let segmentedControl = app.segmentedControls.firstMatch

        if segmentedControl.waitForExistence(timeout: 5) {
            // Tap on List segment
            let listButton = segmentedControl.buttons["List"]
            if listButton.exists {
                listButton.tap()
            }

            // Tap on Grid segment
            let gridButton = segmentedControl.buttons["Grid"]
            if gridButton.exists {
                gridButton.tap()
            }
        }
    }

    func testEventsSearchBar() throws {
        // Navigate to Events
        let tabBar = app.tabBars.firstMatch
        let eventsTab = tabBar.buttons["Events"]

        guard eventsTab.exists else {
            throw XCTSkip("Events tab not found")
        }

        eventsTab.tap()

        // Pull down to reveal search bar (if it's hidden)
        let firstCell = app.cells.firstMatch
        if firstCell.exists {
            firstCell.swipeDown()
        }

        // Look for search field
        let searchField = app.searchFields.firstMatch
        if searchField.waitForExistence(timeout: 3) {
            searchField.tap()
            searchField.typeText("MegaCon")

            // Verify search text was entered
            XCTAssertTrue(searchField.value as? String == "MegaCon")

            // Clear the search
            let clearButton = searchField.buttons["Clear text"]
            if clearButton.exists {
                clearButton.tap()
            }
        }
    }

    // MARK: - Accessibility Tests

    func testAccessibilityLabelsExist() throws {
        // Verify important elements have accessibility labels
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.exists)

        // Check that tab bar buttons are accessible
        for button in tabBar.buttons.allElementsBoundByIndex {
            XCTAssertFalse(button.label.isEmpty, "Tab button should have an accessibility label")
        }
    }

    // MARK: - Pull to Refresh Tests

    func testEventsListPullToRefresh() throws {
        // Navigate to Events
        let tabBar = app.tabBars.firstMatch
        let eventsTab = tabBar.buttons["Events"]

        guard eventsTab.exists else {
            throw XCTSkip("Events tab not found")
        }

        eventsTab.tap()

        // Wait for content to load
        sleep(2)

        // Find the scrollable content and pull to refresh
        let scrollView = app.scrollViews.firstMatch
        if scrollView.exists {
            let startCoordinate = scrollView.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            let endCoordinate = scrollView.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
            startCoordinate.press(forDuration: 0, thenDragTo: endCoordinate)
        }
    }
}
