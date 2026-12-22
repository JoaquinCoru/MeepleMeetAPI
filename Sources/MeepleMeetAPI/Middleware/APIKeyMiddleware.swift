//
//  APIKeyMiddleware.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 21/12/2026.
//


import Vapor

final class APIKeyMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: any AsyncResponder) async throws -> Response {
        guard let header = request.headers["X-API-Key"].first,
              header == "sk-b4d6s5b3hdf6djf738fdjsghd638rjfhduyghHGYH7gsgsak" else {
            throw Abort(.unauthorized)
        }
        return try await next.respond(to: request)
    }
}
