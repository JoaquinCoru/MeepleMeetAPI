//
//  MeepleMeetTokenPayload.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 21/12/2026.
//

import JWT

struct MeepleMeetTokenPayload: JWTPayload {
    var subject: SubjectClaim
    var expiration: ExpirationClaim
    var issuer: IssuerClaim
    var jwkidentifier: JWKIdentifier

    func verify(using algorithm: some JWTAlgorithm) async throws {
        try expiration.verifyNotExpired()
        guard issuer.value == "MeepleMeetAPI" else {
            throw JWTError.invalidHeaderField(reason: "El issuer no corresponde con este servicio.")
        }
    }
}