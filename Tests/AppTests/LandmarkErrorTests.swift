import XCTest
import Foundation
@testable import App

final class LandmarkErrorTests: IntegrationTestCase {

    func testGetNonexistentLandmark() async throws {
        let nonexistentId = UUID()

        let (data, response) = try await client.getRaw("landmarks/\(nonexistentId)")

        XCTAssertEqual(response.statusCode, 404)

        // Verify the error response structure matches what the iOS app expects
        let error = try JSONDecoder().decode(ErrorResponse.self, from: data)
        XCTAssertTrue(error.error)
        XCTAssertEqual(error.code, 404)
        XCTAssertFalse(error.reason.isEmpty)
    }

    func testCreateLandmarkWithInvalidCategory() async throws {
        let input = CreateLandmarkRequest(
            name: "Test",
            location: "Test",
            description: "Test",
            imageName: "test",
            isFeatured: false,
            category: "invalid_category"
        )

        let url = baseURL.appendingPathComponent("landmarks")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(input)
        let (_, errorResponse) = try await URLSession.shared.data(for: request)

        XCTAssertEqual((errorResponse as! HTTPURLResponse).statusCode, 400)
    }

    func testCreateLandmarkWithEmptyName() async throws {
        let input = CreateLandmarkRequest(
            name: "",
            location: "Test",
            description: "Test",
            imageName: "test",
            isFeatured: false,
            category: "mountains"
        )

        let url = baseURL.appendingPathComponent("landmarks")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(input)
        let (_, response) = try await URLSession.shared.data(for: request)

        XCTAssertEqual((response as! HTTPURLResponse).statusCode, 400)
    }

    func testDeleteNonexistentLandmark() async throws {
        let nonexistentId = UUID()

        let response = try await client.delete("landmarks/\(nonexistentId)")

        XCTAssertEqual(response.statusCode, 404)
    }

    func testGetInvalidCategory() async throws {
        let (_, response) = try await client.getRaw("landmarks/category/nonexistent")

        XCTAssertEqual(response.statusCode, 400)
    }
}
