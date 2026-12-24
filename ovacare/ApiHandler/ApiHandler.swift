//
//  ApiHandler.swift
//  ovacare
//
//  Created by SAIL01 on 26/12/25.
//


import Foundation
import Combine
import UIKit


final class APIClient {

    static let shared = APIClient()
    private init() {}

    // ------------------------------------------------
    // MARK: - POST (multipart/form-data)
    // ------------------------------------------------
    func postFormData<T: Decodable>(
        urlString: String,
        parameters: [String: String]
    ) -> AnyPublisher<T, Error> {

        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }

        let boundary = UUID().uuidString

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        request.httpBody = createFormDataBody(
            parameters: parameters,
            boundary: boundary
        )

        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response in

                // 🔍 DEBUG (remove in production)
                if let raw = String(data: data, encoding: .utf8) {
                    print("RAW RESPONSE:", raw)
                }

                guard let http = response as? HTTPURLResponse,
                      200..<300 ~= http.statusCode else {
                    throw URLError(.badServerResponse)
                }
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // ------------------------------------------------
    // MARK: - FILE UPLOAD (multipart/form-data)
    // ------------------------------------------------
    func uploadReport<T: Decodable>(
        urlString: String,
        fileURL: URL,
        parameters: [String: String]
    ) -> AnyPublisher<T, Error> {

        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }

        let boundary = UUID().uuidString

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)",
                         forHTTPHeaderField: "Content-Type")

        var body = Data()

        // parameters (user_id etc)
        for (key, value) in parameters {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }

        // file part — MUST be named "report"
        let filename = fileURL.lastPathComponent
        let fileData = try! Data(contentsOf: fileURL)

        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"report\"; filename=\"\(filename)\"\r\n")
        body.append("Content-Type: application/octet-stream\r\n\r\n")
        body.append(fileData)
        body.append("\r\n--\(boundary)--\r\n")

        request.httpBody = body

        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response in
                print("RAW RESPONSE:", String(decoding: data, as: UTF8.self))
                guard let http = response as? HTTPURLResponse,
                      200..<300 ~= http.statusCode else {
                    throw URLError(.badServerResponse)
                }
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    
    // ------------------------------------------------
    // MARK: - PROFILE UPDATE UPLOAD
    // ------------------------------------------------
    func uploadProfile<T: Decodable>(
        urlString: String,
        parameters: [String: String],
        profileImage: UIImage?
    ) -> AnyPublisher<T, Error> {

        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: urlString)!)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)",
                         forHTTPHeaderField: "Content-Type")

        var body = Data()

        for (key, value) in parameters {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }

        if let image = profileImage,
           let imageData = image.jpegData(compressionQuality: 0.8) {

            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"profile_image\"; filename=\"profile.jpg\"\r\n")
            body.append("Content-Type: image/jpeg\r\n\r\n")
            body.append(imageData)
            body.append("\r\n")
        }

        body.append("--\(boundary)--\r\n")
        request.httpBody = body

        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response in
                if let raw = String(data: data, encoding: .utf8) {
                    print("RAW RESPONSE:", raw)
                }
                guard let http = response as? HTTPURLResponse,
                      200..<300 ~= http.statusCode else {
                    throw URLError(.badServerResponse)
                }
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    // ------------------------------------------------
    // MARK: - GET / URL Encoded Fetch
    // ------------------------------------------------
    func postURLEncoded<T: Decodable>(
        urlString: String,
        parameters: [String: String]
    ) -> AnyPublisher<T, Error> {

        var components = URLComponents(string: urlString)!
        components.queryItems = parameters.map {
            URLQueryItem(name: $0.key, value: $0.value)
        }

        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"

        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response in
                if let raw = String(data: data, encoding: .utf8) {
                    print("RAW RESPONSE:", raw)
                }
                  
                guard let http = response as? HTTPURLResponse,
                      200..<300 ~= http.statusCode else {
                    throw URLError(.badServerResponse)
                }
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }



    // ------------------------------------------------
    // MARK: - Helper (FormData Body Builder)
    // ------------------------------------------------
    private func createFormDataBody(
        parameters: [String: String],
        boundary: String
    ) -> Data {

        var body = Data()

        for (key, value) in parameters {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }

        body.append("--\(boundary)--\r\n")
        return body
    }
}
    
extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

