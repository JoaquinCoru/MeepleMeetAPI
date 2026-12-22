//
//  MeetupsIntegrationTests.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 22/12/2026.
//

import Fluent
import Foundation
import Testing
import VaporTesting
@testable import MeepleMeetAPI

struct MeetupsIntegrationTests {
    @Test("Sin quedadas se devuelve una lista vacía")
    func emptyMeetups() async throws {
        try await withTestApplication { app in
            try await app.testing().test(.GET, "api/v1/meetups", afterResponse: { res async throws in
                #expect(res.status == .ok)
                #expect(try res.content.decode([MeetupDto].self).isEmpty)
            })
        }
    }

    @Test("El listado incluye al anfitrión y los participantes")
    func listingIncludesHostAndParticipants() async throws {
        try await withTestApplication { app in
            let meetup = try await createTestMeetup(on: app.db)
            let id = try meetup.requireID()
            try await app.testing().test(.GET, "api/v1/meetups", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let meetups = try res.content.decode([MeetupDto].self)
                let dto = try #require(meetups.first)
                #expect(dto.id == id)
                #expect(dto.title == "Partida de Catan")
                #expect(dto.host.name == "Ana")
                #expect(dto.participants.map(\.id) == [dto.host.id])
            })
        }
    }

    @Test("El detalle devuelve la quedada o un 404 si no existe")
    func detailAndUnknownMeetup() async throws {
        try await withTestApplication { app in
            let meetup = try await createTestMeetup(on: app.db)
            let id = try meetup.requireID()
            try await app.testing().test(.GET, "api/v1/meetups/\(id)", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let dto = try res.content.decode(MeetupDto.self)
                #expect(dto.id == id)
                #expect(dto.capacity == 4)
                #expect(dto.location == "Cafetería")
            })
            try await app.testing().test(.GET, "api/v1/meetups/\(UUID())", afterResponse: { res async in
                #expect(res.status == .notFound)
            })
        }
    }

    @Test("Una quedada eliminada queda oculta en las consultas")
    func deletedMeetupIsHiddenFromQueries() async throws {
        try await withTestApplication { app in
            let meetup = try await createTestMeetup(on: app.db)
            let id = try meetup.requireID()
            try await meetup.delete(on: app.db)

            try await app.testing().test(.GET, "api/v1/meetups", afterResponse: { res async throws in
                #expect(res.status == .ok)
                #expect(try res.content.decode([MeetupDto].self).isEmpty)
            })
            try await app.testing().test(.GET, "api/v1/meetups/\(id)", afterResponse: { res async in
                #expect(res.status == .notFound)
            })
            let stored = try await Meetup.query(on: app.db).withDeleted().first()
            #expect(stored?.deletedAt != nil)
        }
    }
}
