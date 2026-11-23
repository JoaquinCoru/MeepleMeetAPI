import Fluent
import JWT
import Vapor

struct JWTMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: any AsyncResponder) async throws -> Response {
        guard let bearer = request.headers.bearerAuthorization else {
            throw Abort(.unauthorized, reason: "Se requiere un token Bearer.")
        }

        let payload = try await request.jwt.verify(bearer.token, as: MeepleMeetTokenPayload.self)
        guard let userID = UUID(uuidString: payload.subject.value),
              let user = try await User.find(userID, on: request.db) else {
            throw Abort(.unauthorized, reason: "El token no corresponde a un usuario válido.")
        }

        request.auth.login(user)
        return try await next.respond(to: request)
    }
}
