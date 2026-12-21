//
//  configure.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 29/10/2026.
//

import Fluent
import FluentPostgresDriver
import JWT
import JWTKit
import Vapor
import Redis

func configure(_ app: Application) async throws {
    // Las pruebas pueden registrar su propia base antes de configurar la aplicación.
    if app.databases.ids().isEmpty {
        app.databases.use(
            .postgres(
                configuration: .init(
                    hostname: Environment.get("DATABASE_HOST") ?? "localhost",
                    port: Environment.get("DATABASE_PORT").flatMap(Int.init) ?? 5433,
                    username: Environment.get("DATABASE_USER") ?? "meeplemeet",
                    password: Environment.get("DATABASE_PASSWORD") ?? "local_dev_password",
                    database: Environment.get("DATABASE_DB") ?? "meeplemeet",
                    tls: .disable
                )
            ),
            as: .psql
        )
    }
    
    app.redis.configuration = try RedisConfiguration(hostname: "localhost")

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
