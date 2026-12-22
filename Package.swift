// swift-tools-version: 6.2

//
//  Package.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 29/10/2026.
//

import PackageDescription

let package = Package(
    name: "MeepleMeetAPI",
    platforms: [.macOS(.v15)],
    dependencies: [
        // 💧 A server-side Swift web framework.
        .package(url: "https://github.com/vapor/vapor.git", from: "4.115.0"),
        // 🗄 An ORM for SQL and NoSQL databases.
        .package(url: "https://github.com/vapor/fluent.git", from: "4.9.0"),
        // 🐘 Fluent driver for Postgres.
        .package(url: "https://github.com/vapor/fluent-postgres-driver.git", from: "2.8.0"),
        // 🔐 JWT, native implementation for Vapor
        .package(url: "https://github.com/vapor/jwt.git", from: "5.0.0"),
        // 📊 REDIS for realtime database
        .package(url: "https://github.com/vapor/redis.git", from: "4.0.0"),
        .package(url: "https://github.com/vapor/fluent-sqlite-driver.git", from: "4.9.0")
    ],
    targets: [
        .executableTarget(name: "MeepleMeetAPI", dependencies: [
            .product(name: "Vapor", package: "vapor"),
            .product(name: "Fluent", package: "fluent"),
            .product(name: "FluentPostgresDriver", package: "fluent-postgres-driver"),
            .product(name: "JWT", package: "jwt"),
            .product(name: "Redis", package: "redis")
        ],
          swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "MeepleMeetAPITests",
            dependencies: [
                .target(name: "MeepleMeetAPI"),
                .product(name: "VaporTesting", package: "vapor"),
                .product(name: "Fluent", package: "fluent"),
                .product(name: "FluentSQLiteDriver", package: "fluent-sqlite-driver")
            ],
            swiftSettings: swiftSettings
        )
    ]
)

var swiftSettings: [SwiftSetting] { [
    .swiftLanguageMode(.v6),
    .defaultIsolation(nil),  // nonisolated por defecto
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableExperimentalFeature("StrictConcurrency=complete")
] }
