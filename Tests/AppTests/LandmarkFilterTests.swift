import XCTest
import Fluent
@testable import App

final class LandmarkFilterTests: IntegrationTestCase {

    func testGetFeaturedLandmarks() async throws {
        // Seed a mix of featured and non-featured landmarks
        try await seedLandmark(name: "Featured One", isFeatured: true, category: .mountains)
        try await seedLandmark(name: "Not Featured", isFeatured: false, category: .lakes)
        try await seedLandmark(name: "Featured Two", isFeatured: true, category: .bridges)

        let (landmarks, response) = try await client.get(
            "landmarks/featured",
            as: [LandmarkResponse].self
        )

        XCTAssertEqual(response.statusCode, 200)
        XCTAssertEqual(landmarks.count, 2)
        XCTAssert(landmarks.allSatisfy { $0.isFeatured })
    }

    func testGetLandmarksByCategory() async throws {
        try await seedLandmark(name: "Mountain One", isFeatured: false, category: .mountains)
        try await seedLandmark(name: "Lake One", isFeatured: false, category: .lakes)
        try await seedLandmark(name: "Mountain Two", isFeatured: true, category: .mountains)

        let (landmarks, response) = try await client.get(
            "landmarks/category/mountains",
            as: [LandmarkResponse].self
        )

        XCTAssertEqual(response.statusCode, 200)
        XCTAssertEqual(landmarks.count, 2)
        XCTAssert(landmarks.allSatisfy { $0.category == "mountains" })
    }

    func testGetLandmarksByCategoryReturnsEmptyForNoMatches() async throws {
        try await seedLandmark(name: "Mountain", isFeatured: false, category: .mountains)

        let (landmarks, response) = try await client.get(
            "landmarks/category/bridges",
            as: [LandmarkResponse].self
        )

        XCTAssertEqual(response.statusCode, 200)
        XCTAssertEqual(landmarks.count, 0)
    }
}
