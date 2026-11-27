//
//  CollectionController.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 23/11/2026.
//

import Fluent
import Vapor

struct CollectionController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let collection = routes.grouped("api", "v1", "collection")
            .grouped(JWTMiddleware())
        collection.get(use: getCollection)
        collection.post(":gameID", use: addGame)
        collection.delete(":gameID", use: deleteGame)
    }

    func getCollection(req: Request) async throws -> [CollectionGameResponse] {
        let user = try req.auth.require(User.self)
        let userID = try user.requireID()
        let entries = try await CollectionEntry.query(on: req.db)
            .filter(\.$user.$id == userID)
            .with(\.$game)
            .all()

        return try entries.map { entry in
            let game = entry.game
            return CollectionGameResponse(
                id: try game.requireID(),
                title: game.title,
                description: game.description,
                rulesURL: game.rulesURL,
                minPlayers: game.minPlayers,
                maxPlayers: game.maxPlayers,
                durationMinutes: game.durationMinutes,
                image: game.image
            )
        }
    }

    func addGame(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(User.self)
        guard let gameID = req.parameters.get("gameID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "El id del juego debe ser un UUID válido.")
        }
        guard try await Game.find(gameID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "No se encontró el juego.")
        }

        let userID = try user.requireID()
        if try await CollectionEntry.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$game.$id == gameID)
            .first() != nil {
            throw Abort(.conflict, reason: "El juego ya está en tu ludoteca.")
        }

        try await CollectionEntry(userID: userID, gameID: gameID).save(on: req.db)
        return .created
    }

    func deleteGame(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(User.self)
        guard let gameID = req.parameters.get("gameID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "El id del juego debe ser un UUID válido.")
        }

        let userID = try user.requireID()
        guard let entry = try await CollectionEntry.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$game.$id == gameID)
            .first() else {
            throw Abort(.notFound, reason: "El juego no está en tu ludoteca.")
        }

        try await entry.delete(on: req.db)
        return .noContent
    }
}

