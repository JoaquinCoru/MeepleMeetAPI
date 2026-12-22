//
//  AuthController.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 19/11/2026.
//

import Fluent
import JWT
import Vapor
import Redis

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let auth = routes.grouped("api", "v1", "auth")
        auth.grouped(APIKeyMiddleware()).post("register", use: register)
        auth.grouped(JWTMiddleware()).get("me", use: currentUser)
        let login = auth.grouped(User.authenticator(), User.guardMiddleware())
        login.post("login", use: self.login)
        let jwtProtect = auth.grouped(JWTMiddleware())
        jwtProtect.get("logout", use: logout)
    }

    func currentUser(req: Request) async throws -> UserInfoDto {
        let user = try req.auth.require(User.self)
        return try user.toDto()
    }

    func register(req: Request) async throws -> HTTPStatus {
        let input = try req.content.decode(RegisterRequest.self)
        let name = input.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = input.email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let password = input.password

        guard !name.isEmpty, email.contains("@"), password.count >= 8 else {
            throw Abort(.badRequest, reason: "Nombre, email válido y contraseña de al menos 8 caracteres son obligatorios.")
        }

        if try await User.query(on: req.db).filter(\.$email == email).first() != nil {
            throw Abort(.conflict, reason: "Ya existe una cuenta con ese email.")
        }

        let user = User(name: name, email: email, passwordHash: try Bcrypt.hash(password))
        try await user.save(on: req.db)
        return .created
    }

    func login(req: Request) async throws -> LoginResponse {
        let user = try req.auth.require(User.self)
        let userID = try user.requireID()
        let payload = MeepleMeetTokenPayload(
            subject: SubjectClaim(value: userID.uuidString),
            expiration: ExpirationClaim(value: Date().addingTimeInterval(60 * 60 * 24)),
            issuer: IssuerClaim(value: "MeepleMeetAPI"),
            jwkidentifier: JWKIdentifier(string: UUID().uuidString)
        )
        let token = try await req.jwt.sign(payload)
        return LoginResponse(token: token, user: try user.toDto())
    }
    
    func logout(req: Request) async throws -> HTTPStatus {
        let payload = try await req.jwt.verify(as: MeepleMeetTokenPayload.self)
        try await invalidateToken(payload: payload, on: req)
        return .accepted
    }
    
    func invalidateToken(payload: MeepleMeetTokenPayload, on req: Request) async throws {
        let ttl = max(0, Int(payload.expiration.value.timeIntervalSinceNow))
        guard ttl > 0 else { return }
        let key = RedisKey(payload.jwkidentifier.string)
        try await req.redis.setex(key, toJSON: payload, expirationInSeconds: ttl)
    }
}

private struct RegisterRequest: Content {
    let name: String
    let email: String
    let password: String
}


