//
//  User.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 29/10/2026.
//

import Fluent
import Vapor

final class User: Model, @unchecked Sendable {
    static let schema = "users"
    @ID(key: .id) var id: UUID?
    @Field(key: "name") var name: String
    @Field(key: "email") var email: String
    @Field(key: "password_hash") var passwordHash: String
    @OptionalField(key: "bio") var bio: String?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?
    @Timestamp(key: "updated_at", on: .update) var updatedAt: Date?
    @Timestamp(key: "deleted_at", on: .delete) var deletedAt: Date?

    init() {}
    init(id: UUID? = nil, name: String, email: String, passwordHash: String, bio: String? = nil) {
        self.id = id; self.name = name; self.email = email; self.passwordHash = passwordHash; self.bio = bio
    }
}

extension User: ModelAuthenticatable {
    static var usernameKey: KeyPath<User, FieldProperty<User, String>> { \.$email }
    static var passwordHashKey: KeyPath<User, FieldProperty<User, String>> { \.$passwordHash }

    func verify(password: String) throws -> Bool {
        try Bcrypt.verify(password, created: passwordHash)
    }
}

extension User {
    func toDto() throws -> UserInfoDto {
        UserInfoDto(
            id: try requireID(),
            name: name,
            email: email
        )
    }
}
