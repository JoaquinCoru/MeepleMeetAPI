//
//  DevSeedDataMigration.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 19/12/2026.
//

import Fluent
import Vapor

/// Importa una instantánea local en una base vacía, dentro de una transacción.
struct DevSeedDataMigration: AsyncMigration {
    private struct UserRow: Decodable, Sendable {
        let id: UUID
        let name: String
        let email: String
        let passwordHash: String
        let bio: String?
        let createdAt: Date?
        let updatedAt: Date?
        let deletedAt: Date?
    }

    private struct GameRow: Decodable, Sendable {
        let id: UUID
        let title: String
        let description: String?
        let minPlayers: Int?
        let maxPlayers: Int?
        let durationMinutes: Int?
        let rulesUrl: String?
        let imageUrl: String?
        let createdAt: Date?
        let updatedAt: Date?
    }

    private struct CollectionRow: Decodable, Sendable {
        let id: UUID
        let userId: UUID
        let gameId: UUID
        let createdAt: Date?
    }

    private struct MeetupRow: Decodable, Sendable {
        let id: UUID
        let title: String
        let description: String?
        let startsAt: Date
        let location: String
        let capacity: Int
        let game: String
        let hostId: UUID
        let createdAt: Date?
        let updatedAt: Date?
        let deletedAt: Date?
    }

    private struct ParticipantRow: Decodable, Sendable {
        let id: UUID
        let meetupId: UUID
        let userId: UUID
        let createdAt: Date?
    }

    private struct Seed: Decodable, Sendable {
        let users: [UserRow]
        let games: [GameRow]
        let collectionEntries: [CollectionRow]
        let meetups: [MeetupRow]
        let meetupParticipants: [ParticipantRow]
    }
    
    private func loadSeed() throws -> Seed {
        let path = DirectoryConfiguration.detect().workingDirectory
            .appending("jsons/seed_all.json")
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .secondsSince1970
        return try decoder.decode(Seed.self, from: data)
    }

    func prepare(on database: any Database) async throws {
        let seed = try loadSeed()

        try await database.transaction { db in
            let users = try await User.query(on: db).withDeleted().count()
            let games = try await Game.query(on: db).count()
            let collections = try await CollectionEntry.query(on: db).count()
            let meetups = try await Meetup.query(on: db).withDeleted().count()
            let participants = try await MeetupParticipant.query(on: db).count()
            guard users + games + collections + meetups + participants == 0 else {
                throw Abort(.conflict, reason: "La importación requiere una base de destino vacía.")
            }

            // Fluent actualiza los timestamps de creación al insertar.
            // Las consultas posteriores restauran los valores de la instantánea.
            for row in seed.users {
                let user = User(id: row.id, name: row.name, email: row.email,
                                passwordHash: row.passwordHash, bio: row.bio)
                user.deletedAt = row.deletedAt
                try await user.create(on: db)
                try await User.query(on: db).withDeleted().filter(\.$id == row.id)
                    .set(\.$createdAt, to: row.createdAt)
                    .set(\.$updatedAt, to: row.updatedAt).update()
            }
            for row in seed.games {
                let game = Game(id: row.id, title: row.title, description: row.description,
                                minPlayers: row.minPlayers, maxPlayers: row.maxPlayers,
                                durationMinutes: row.durationMinutes, rulesURL: row.rulesUrl,
                                image: row.imageUrl)
                try await game.create(on: db)
                try await Game.query(on: db).filter(\.$id == row.id)
                    .set(\.$createdAt, to: row.createdAt)
                    .set(\.$updatedAt, to: row.updatedAt).update()
            }
            for row in seed.collectionEntries {
                let entry = CollectionEntry(userID: row.userId, gameID: row.gameId)
                entry.id = row.id
                try await entry.create(on: db)
                try await CollectionEntry.query(on: db).filter(\.$id == row.id)
                    .set(\.$createdAt, to: row.createdAt).update()
            }
            for row in seed.meetups {
                let meetup = Meetup()
                meetup.id = row.id
                meetup.title = row.title
                meetup.description = row.description
                meetup.startsAt = row.startsAt
                meetup.location = row.location
                meetup.capacity = row.capacity
                meetup.game = row.game
                meetup.$host.id = row.hostId
                meetup.deletedAt = row.deletedAt
                try await meetup.create(on: db)
                try await Meetup.query(on: db).withDeleted().filter(\.$id == row.id)
                    .set(\.$createdAt, to: row.createdAt)
                    .set(\.$updatedAt, to: row.updatedAt).update()
            }
            for row in seed.meetupParticipants {
                let participant = MeetupParticipant(meetupID: row.meetupId, userID: row.userId)
                participant.id = row.id
                try await participant.create(on: db)
                try await MeetupParticipant.query(on: db).filter(\.$id == row.id)
                    .set(\.$createdAt, to: row.createdAt).update()
            }
        }
    }

    func revert(on database: any Database) async throws {
        try await database.transaction { db in
            try await MeetupParticipant.query(on: db).delete()
            try await CollectionEntry.query(on: db).delete()
            try await Meetup.query(on: db).withDeleted().delete(force: true)
            try await Game.query(on: db).delete()
        }
    }
}
