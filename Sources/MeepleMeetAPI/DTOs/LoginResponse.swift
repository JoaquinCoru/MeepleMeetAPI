//
//  LoginResponse.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 05/12/2026.
//

import Vapor

struct LoginResponse: Content {
    let token: String
    let user: UserInfoDto
}
