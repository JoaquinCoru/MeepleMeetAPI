//
//  routes.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 29/10/2026.
//

import Vapor

func routes(_ app: Application) throws {
    app.get("health") { _ in HealthResponse(status: "ok", service: "MeepleMeetAPI") }
    try app.register(collection: GamesController())
    try app.register(collection: AuthController())
    try app.register(collection: CollectionController())
    try app.register(collection: MeetupController())
}

struct HealthResponse: Content {
    let status: String
    let service: String
}
