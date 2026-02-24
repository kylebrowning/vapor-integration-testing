import Foundation

struct TestClient {
    let baseURL: URL
    private let session = URLSession.shared
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    func get<T: Decodable>(_ path: String, as type: T.Type) async throws -> (T, HTTPURLResponse) {
        let url = baseURL.appendingPathComponent(path)
        let (data, response) = try await session.data(from: url)
        let httpResponse = response as! HTTPURLResponse
        let decoded = try decoder.decode(T.self, from: data)
        return (decoded, httpResponse)
    }

    func post<T: Decodable, B: Encodable>(_ path: String, body: B, as type: T.Type) async throws -> (T, HTTPURLResponse) {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        let (data, response) = try await session.data(for: request)
        let httpResponse = response as! HTTPURLResponse
        let decoded = try decoder.decode(T.self, from: data)
        return (decoded, httpResponse)
    }

    func put<T: Decodable, B: Encodable>(_ path: String, body: B, as type: T.Type) async throws -> (T, HTTPURLResponse) {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        let (data, response) = try await session.data(for: request)
        let httpResponse = response as! HTTPURLResponse
        let decoded = try decoder.decode(T.self, from: data)
        return (decoded, httpResponse)
    }

    func delete(_ path: String) async throws -> HTTPURLResponse {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        let (_, response) = try await session.data(for: request)
        return response as! HTTPURLResponse
    }

    func getRaw(_ path: String) async throws -> (Data, HTTPURLResponse) {
        let url = baseURL.appendingPathComponent(path)
        let (data, response) = try await session.data(from: url)
        return (data, response as! HTTPURLResponse)
    }
}
