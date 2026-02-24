import XCTest
import Vapor
import Fluent
import FluentSQLiteDriver
@testable import App

class IntegrationTestCase: XCTestCase {
    var app: Application!
    var port: Int!
    var baseURL: URL { URL(string: "http://localhost:\(port!)")! }

    override func setUp() async throws {
        app = try await Application.make(.testing)

        // Use in-memory SQLite for test isolation
        app.databases.use(.sqlite(.memory), as: .sqlite)

        // Clear default error middleware and use our custom one
        app.middleware = .init()
        app.middleware.use(CustomErrorMiddleware())

        // Run migrations
        app.migrations.add(CreateLandmark())
        try await app.autoMigrate()

        // Bind to a random available port
        app.http.server.configuration.port = 0
        try await app.startup()

        // Capture the actual port assigned by the OS
        port = app.http.server.shared.localAddress?.port

        try await super.setUp()
    }

    override func tearDown() async throws {
        try await app.asyncShutdown()
        try await super.tearDown()
    }
}

// MARK: - Test Client

extension IntegrationTestCase {
    var client: TestClient {
        TestClient(baseURL: baseURL)
    }
}

// MARK: - Seeding Helpers

extension IntegrationTestCase {

    @discardableResult
    func seedLandmarks(count: Int) async throws -> [LandmarkModel] {
        var models: [LandmarkModel] = []
        let categories: [LandmarkCategory] = [.mountains, .lakes, .bridges]

        for i in 0..<count {
            let model = LandmarkModel(
                name: "Landmark \(i)",
                location: "Location \(i)",
                description: "Description for landmark \(i).",
                imageName: "image\(i)",
                isFeatured: i % 2 == 0,
                category: categories[i % categories.count]
            )
            try await model.save(on: app.db)
            models.append(model)
        }

        return models
    }

    @discardableResult
    func seedLandmark(
        name: String,
        isFeatured: Bool,
        category: LandmarkCategory
    ) async throws -> LandmarkModel {
        let model = LandmarkModel(
            name: name,
            location: "\(name) Location",
            description: "Description for \(name).",
            imageName: name.lowercased().replacingOccurrences(of: " ", with: ""),
            isFeatured: isFeatured,
            category: category
        )
        try await model.save(on: app.db)
        return model
    }
}
