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
        meetups.grouped(JWTMiddleware()).post("create",use: create)
        let authenticatedMeetups = meetups.grouped(JWTMiddleware())
        authenticatedMeetups.get("next", use: getLatestJoinedMeetup)
        authenticatedMeetups.post(":meetupID", "participants", use: addParticipant)
        authenticatedMeetups.delete(":meetupID", "participants", use: removeParticipant)
        authenticatedMeetups.delete(":meetupID", use: removeMeetup)
        meetups.get(":meetupID", use: getMeetup)
        meetups.get(use: getMeetups)
    }

    func addParticipant(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(User.self)
        guard let meetupID = req.parameters.get("meetupID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "El identificador de la quedada no es válido.")
        }

        guard let meetup = try await Meetup.find(meetupID, on: req.db) else {
            throw Abort(.notFound, reason: "No se ha encontrado la quedada.")
        }

        let userID = try user.requireID()
        let existingParticipant = try await MeetupParticipant.query(on: req.db)
            .filter(\.$meetup.$id == meetupID)
            .filter(\.$user.$id == userID)
            .first()
        guard existingParticipant == nil else {
            throw Abort(.conflict, reason: "Ya participas en esta quedada.")
        }

        let participantCount = try await MeetupParticipant.query(on: req.db)
            .filter(\.$meetup.$id == meetupID)
            .count()
        guard participantCount < meetup.capacity else {
            throw Abort(.conflict, reason: "La quedada ha alcanzado su aforo máximo.")
        }

        try await meetup.$participants.attach(user, method: .ifNotExists, on: req.db)
        return .created
    }

    func removeParticipant(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(User.self)
        guard let meetupID = req.parameters.get("meetupID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "El identificador de la quedada no es válido.")
        }

        guard try await Meetup.find(meetupID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "No se ha encontrado la quedada.")
        }

        let userID = try user.requireID()
        guard let participant = try await MeetupParticipant.query(on: req.db)
            .filter(\.$meetup.$id == meetupID)
            .filter(\.$user.$id == userID)
            .first() else {
            throw Abort(.notFound, reason: "No participas en esta quedada.")
        }

        try await participant.delete(on: req.db)
        return .noContent
    }
    
    func removeMeetup(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(User.self)
        guard let meetupID = req.parameters.get("meetupID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "El identificador de la quedada no es válido.")
        }
        
        let userID = try user.requireID()
        guard let meetup = try await Meetup.find(meetupID, on: req.db) else {
            throw Abort(.notFound, reason: "Meetup no encontrado")
        }
        
        guard userID == meetup.$host.id else {
            throw Abort(.notFound, reason: "Usuario no autorizado a eliminar")
        }

        try await meetup.delete(on: req.db)
    
        return .noContent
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

    func getLatestJoinedMeetup(req: Request) async throws -> MeetupDto {
        let user = try req.auth.require(User.self)
        let userID = try user.requireID()

        guard let meetup = try await Meetup.query(on: req.db)
            .join(MeetupParticipant.self, on: \Meetup.$id == \MeetupParticipant.$meetup.$id)
            .filter(MeetupParticipant.self, \.$user.$id == userID)
            .filter(\.$startsAt >= Date())
            .sort(\.$startsAt, .ascending)
            .with(\.$participants)
            .with(\.$host)
            .first()
        else {
            throw Abort(.notFound, reason: "No participas en ninguna quedada.")
        }

        return try meetup.toDto()
    }

    func getMeetup(req: Request) async throws -> MeetupDto {
        guard let meetupID = req.parameters.get("meetupID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "El identificador de la quedada no es válido.")
        }

        guard let meetup = try await Meetup.query(on: req.db)
            .filter(\.$id == meetupID)
            .with(\.$participants)
            .with(\.$host)
            .first()
        else {
            throw Abort(.notFound, reason: "No se ha encontrado la quedada.")
        }

        return try meetup.toDto()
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
