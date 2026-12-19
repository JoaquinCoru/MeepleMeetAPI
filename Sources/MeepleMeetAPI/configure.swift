//
//  configure.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 29/10/2026.
//

import Fluent
import FluentSQLiteDriver
import JWT
import JWTKit
import Vapor

func configure(_ app: Application) async throws {
    let databasePath = Environment.get("DATABASE_PATH") ?? app.directory.workingDirectory + "meeplemeet.sqlite"
    app.databases.use(.sqlite(.file(databasePath)), as: .sqlite)



    app.migrations.add(CreateUser())
    app.migrations.add(CreateGame())
    let importDevSeed = app.environment == .development && Environment.get("IMPORT_DEV_SEED") == "1"
    app.migrations.add(CreateCollectionEntry())
    app.migrations.add(CreateMeetup())
    app.migrations.add(CreateMeetupParticipant())
    if importDevSeed {
        app.migrations.add(DevSeedDataMigration())
    }

    try routes(app)
    try await app.autoMigrate()
    
    // La clave privada ES256 firma los JWT. La pública correspondiente se
    // puede compartir con otros servicios para verificar sus firmas.
    let privateKeyURL = URL(fileURLWithPath: app.directory.workingDirectory.appending("keys/meeplemeet_ecdsa-private.pem"))
    let privateKeyPEM = try String(contentsOf: privateKeyURL, encoding: .utf8)
    let privateKey = try ES256PrivateKey(pem: privateKeyPEM)
    await app.jwt.keys.add(ecdsa: privateKey)
}
