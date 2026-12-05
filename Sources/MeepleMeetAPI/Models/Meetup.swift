//
//  Meetup.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 29/10/2026.
//

import Fluent
import Vapor

final class Meetup: Model, @unchecked Sendable {
    static let schema = "meetups"
    @ID(key: .id) var id: UUID?
    @Field(key: "title") var title: String
    @OptionalField(key: "description") var description: String?
    @Field(key: "starts_at") var startsAt: Date
    @Field(key: "location") var location: String
    @Field(key: "capacity") var capacity: Int
    @Field(key: "game") var game: String
    @Parent(key: "host_id") var host: User
    @Siblings(through: MeetupParticipant.self, from: \.$meetup, to: \.$user)
    var participants: [User]
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?
    @Timestamp(key: "updated_at", on: .update) var updatedAt: Date?
    @Timestamp(key: "deleted_at", on: .delete) var deletedAt: Date?
    init() {}
}

extension Meetup {
    func toDto() throws -> MeetupDto {
        MeetupDto(
            id: try requireID(),
            title: title,
            description: description,
            startsAt: startsAt,
            location: location,
            capacity: capacity,
            game: game,
            host: try host.toDto(),
            participants: try participants.map { try $0.toDto() }
        )
    }
}
