//
//  GameDto.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 23/11/2026.
//

import Vapor

struct GameDto: Content {
    let id: UUID
    let title: String
    let description: String?
    let rulesURL: String?
    let minPlayers: Int?
    let maxPlayers: Int?
    let durationMinutes: Int?
    let image: String?
}
