//
//  MeetupDto.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 05/12/2026.
//

import Vapor

struct MeetupDto: Content {
    let id: UUID
    let title: String
    let description: String?
    let startsAt: Date
    let location: String
    let capacity: Int
    let game: String
    let host: UserInfoDto
    let participants: [UserInfoDto]
}
