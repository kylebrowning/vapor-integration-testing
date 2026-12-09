import FluentPostgresDriver
import Logging

/// Creates and drops the databases that the integration tests use.
///
/// `CREATE DATABASE` cannot run on the database that it creates, so these
/// commands use a separate connection to the server.
enum ScratchDatabase {
    static func create(_ name: String, serverURL: String) async throws {
        try await run(#"CREATE DATABASE "\#(name)""#, serverURL: serverURL)
    }

    static func drop(_ name: String, serverURL: String) async throws {
        try await run(#"DROP DATABASE IF EXISTS "\#(name)" WITH (FORCE)"#, serverURL: serverURL)
    }

    private static func run(_ sql: String, serverURL: String) async throws {
        let logger = Logger(label: "scratch-database")
        let configuration = try SQLPostgresConfiguration(url: serverURL).coreConfiguration
        let connection = try await PostgresConnection.connect(
            configuration: configuration,
            id: 0,
            logger: logger
        )
        do {
            // The name comes from a UUID, so it is safe to put in the SQL.
            try await connection.query(PostgresQuery(unsafeSQL: sql), logger: logger)
        } catch {
            try? await connection.close()
            throw error
        }
        try await connection.close()
    }
}
