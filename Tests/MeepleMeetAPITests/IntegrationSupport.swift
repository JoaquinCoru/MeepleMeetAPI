//
//  IntegrationSupport.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 22/12/2026.
//

import Fluent
import FluentSQLiteDriver
import VaporTesting
@testable import MeepleMeetAPI

func withTestApplication(_ test: @Sendable (Application) async throws -> Void) async throws {
    try await withApp(configure: { app in
        app.databases.use(.sqlite(.memory), as: .sqlite, isDefault: true)
        app.migrations.add(CreateUser())
        app.migrations.add(CreateGame())
        app.migrations.add(CreateMeetup())
        app.migrations.add(CreateMeetupParticipant())
        try app.register(collection: GamesController())
        try app.register(collection: MeetupController())
        try await app.autoMigrate()
    }, test)
}

func createTestMeetup(on db: any Database) async throws -> Meetup {
    let host = User(name: "Ana", email: "ana@example.com", passwordHash: "fixture")
    try await host.create(on: db)
    let meetup = Meetup()
    meetup.title = "Partida de Catan"
    meetup.description = "Una partida de prueba"
    meetup.startsAt = Date(timeIntervalSinceNow: 86_400)
    meetup.location = "Cafetería"
    meetup.capacity = 4
    meetup.game = "Catan"
    meetup.$host.id = try host.requireID()
    try await meetup.create(on: db)
    try await meetup.$participants.attach(host, on: db)
    return meetup
}
