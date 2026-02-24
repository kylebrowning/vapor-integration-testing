import XCTest
import Fluent
@testable import App

final class LandmarkCRUDTests: IntegrationTestCase {

    func testCreateLandmark() async throws {
        let input = CreateLandmarkRequest(
            name: "Golden Gate Bridge",
            location: "San Francisco, CA",
            description: "An iconic suspension bridge.",
            imageName: "goldengate",
            isFeatured: true,
            category: "bridges"
        )

        let (landmark, response) = try await client.post(
            "landmarks",
            body: input,
            as: LandmarkResponse.self
        )

        XCTAssertEqual(response.statusCode, 200)
        XCTAssertNotNil(landmark.id)
        XCTAssertEqual(landmark.name, input.name)
        XCTAssertEqual(landmark.location, input.location)
        XCTAssertEqual(landmark.isFeatured, input.isFeatured)
        XCTAssertEqual(landmark.category, input.category)

        // Verify it's actually in the database
        let count = try await LandmarkModel.query(on: app.db).count()
        XCTAssertEqual(count, 1)
    }

    func testGetAllLandmarks() async throws {
        try await seedLandmarks(count: 3)

        let (landmarks, response) = try await client.get(
            "landmarks",
            as: [LandmarkResponse].self
        )

        XCTAssertEqual(response.statusCode, 200)
        XCTAssertEqual(landmarks.count, 3)
    }

    func testGetSingleLandmark() async throws {
        let seeded = try await seedLandmarks(count: 1)
        let id = seeded[0].id!

        let (landmark, response) = try await client.get(
            "landmarks/\(id)",
            as: LandmarkResponse.self
        )

        XCTAssertEqual(response.statusCode, 200)
        XCTAssertEqual(landmark.id, id)
        XCTAssertEqual(landmark.name, seeded[0].name)
    }

    func testUpdateLandmark() async throws {
        let seeded = try await seedLandmarks(count: 1)
        let id = seeded[0].id!

        let update = CreateLandmarkRequest(
            name: "Updated Name",
            location: "Updated Location",
            description: "Updated description.",
            imageName: "updated",
            isFeatured: false,
            category: "lakes"
        )

        let (landmark, response) = try await client.put(
            "landmarks/\(id)",
            body: update,
            as: LandmarkResponse.self
        )

        XCTAssertEqual(response.statusCode, 200)
        XCTAssertEqual(landmark.name, update.name)
        XCTAssertEqual(landmark.category, update.category)

        // Verify the database was updated
        let model = try await LandmarkModel.find(id, on: app.db)
        XCTAssertEqual(model?.name, update.name)
    }

    func testDeleteLandmark() async throws {
        let seeded = try await seedLandmarks(count: 1)
        let id = seeded[0].id!

        let response = try await client.delete("landmarks/\(id)")

        XCTAssertEqual(response.statusCode, 204)

        // Verify it's gone from the database
        let count = try await LandmarkModel.query(on: app.db).count()
        XCTAssertEqual(count, 0)
    }
}
