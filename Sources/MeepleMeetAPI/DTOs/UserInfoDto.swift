//
//  UserInfoDto.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 05/12/2026.
//

import Vapor

struct UserInfoDto: Content {
    let id: UUID
    let name: String
    let email: String
}
