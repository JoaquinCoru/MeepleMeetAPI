//
//  GamesController.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 29/10/2026.
//

import Foundation
import Fluent
import Vapor

struct GamesController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let games = routes.grouped("api", "v1", "games")
        games.get(use: getGames)
        games.get("search", use: searchGames)
        games.get(":gameID", use: getGame)
    }

    func searchGames(req: Request) async throws -> [GameDto] {
        guard let name = req.query[String.self, at: "name"]?.trimmingCharacters(in: .whitespacesAndNewlines),
              !name.isEmpty else {
            throw Abort(.badRequest, reason: "El parámetro name es obligatorio.")
        }

        let normalizedName = normalizeForSearch(name)
        let games = try await Game.query(on: req.db)
            .sort(\.$title)
            .all()
        let results = games.filter {
            normalizeForSearch($0.title).contains(normalizedName)
        }
        return try results.map { try $0.toDto() }
    }

    func getGames(req: Request) async throws -> [GameDto] {
        let query = req.query[String.self, at: "q"]
        var games = Game.query(on: req.db)
        if let query, !query.isEmpty {
            games = games.filter(\.$title ~~ "%\(query)%")
        }
        let results = try await games.sort(\.$title).all()
        return try results.map { try $0.toDto() }
    }

    func getGame(req: Request) async throws -> GameDto {
        guard let game = try await Game.find(req.parameters.get("gameID"), on: req.db) else {
            throw Abort(.notFound)
        }
        return try game.toDto()
    }
}

private func normalizeForSearch(_ value: String) -> String {
    value.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "es_ES"))
}
