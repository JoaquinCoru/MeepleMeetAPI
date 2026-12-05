//
//  MeetupController.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 03/12/2026.
//

import Fluent
import Vapor

struct MeetupController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let meetups = routes.grouped("api", "v1", "meetups")
            .grouped(JWTMiddleware())
        meetups.post("create",use: create)
        meetups.get(use: getMeetups)
    }

    func create(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(User.self)
        let input = try req.content.decode(CreateMeetupRequest.self)

        let title = input.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let game = input.game.trimmingCharacters(in: .whitespacesAndNewlines)
        let location = input.location.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, !game.isEmpty, !location.isEmpty else {
            throw Abort(.badRequest, reason: "El título, el juego y el lugar son obligatorios.")
        }
        guard input.startsAt > Date() else {
            throw Abort(.badRequest, reason: "La fecha de la quedada debe ser futura.")
        }
        guard input.capacity > 0 else {
            throw Abort(.badRequest, reason: "El aforo debe ser mayor que cero.")
        }

        let hostID = try user.requireID()
        let meetup = Meetup()
        meetup.title = title
        meetup.description = input.description?.trimmingCharacters(in: .whitespacesAndNewlines)
        meetup.startsAt = input.startsAt
        meetup.location = location
        meetup.capacity = input.capacity
        meetup.game = game
        meetup.$host.id = hostID
        try await meetup.save(on: req.db)
        try await meetup.$participants.attach(user, on: req.db)

        return .created
    }

    func getMeetups(req: Request) async throws -> [MeetupDto] {
        let query = Meetup.query(on: req.db)
            .with(\.$participants)
            .with(\.$host)

        let meetups = try await query.all()
        return try meetups.map { try $0.toDto() }
    }
}

private struct CreateMeetupRequest: Content {
    let title: String
    let description: String?
    let startsAt: Date
    let location: String
    let capacity: Int
    let game: String
}
