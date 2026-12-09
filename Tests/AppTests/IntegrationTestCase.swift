import XCTest
import Vapor
import Fluent
import FluentPostgresDriver
@testable import App

class IntegrationTestCase: XCTestCase {
    var app: Application!
    var port: Int!
    var baseURL: URL { URL(string: "http://localhost:\(port!)")! }

    private var serverURL: String!
    private var databaseName: String!

    override func setUp() async throws {
        guard let serverURL = Environment.get("DATABASE_URL") else {
            throw XCTSkip("Set DATABASE_URL to a Postgres server to run the integration tests.")
        }
        self.serverURL = serverURL

        // Give each test its own empty database
        databaseName = "test_" + UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
        try await ScratchDatabase.create(databaseName, serverURL: serverURL)

        app = try await Application.make(.testing)

        var configuration = try SQLPostgresConfiguration(url: serverURL)
        configuration.coreConfiguration.database = databaseName
        app.databases.use(.postgres(configuration: configuration), as: .psql)

        // Clear default error middleware and use our custom one
        app.middleware = .init()
        app.middleware.use(CustomErrorMiddleware())

        // Run migrations
        app.migrations.add(CreateLandmark())
        try await app.autoMigrate()

        try routes(app)

        // Start the HTTP server on a random available port. Do not call
        // app.startup(): it reads the test runner's arguments as a command.
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))

        // Capture the actual port assigned by the OS
        port = app.http.server.shared.localAddress?.port

        try await super.setUp()
    }

    override func tearDown() async throws {
        await app?.server.shutdown()
        try await app?.asyncShutdown()
        if let databaseName {
            try await ScratchDatabase.drop(databaseName, serverURL: serverURL)
        }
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
