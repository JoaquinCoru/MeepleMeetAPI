//
//  GamesIntegrationTests.swift
//  MeepleMeetAPI
//
//  Created by Joaquín Corugedo Rodríguez on 22/12/2026.
//

import Testing
import VaporTesting
@testable import MeepleMeetAPI

struct GamesIntegrationTests {
    @Test("El catálogo vacío devuelve una lista vacía")
    func emptyCatalog() async throws {
        try await withTestApplication { app in
            try await app.testing().test(.GET, "api/v1/games", afterResponse: { res async throws in
                #expect(res.status == .ok)
                #expect(try res.content.decode([GameDto].self).isEmpty)
            })
        }
    }

    @Test("El catálogo se ordena por título")
    func catalogIsSortedByTitle() async throws {
        try await withTestApplication { app in
            try await Game(title: "Catan").create(on: app.db)
            try await Game(title: "Azul").create(on: app.db)
            try await app.testing().test(.GET, "api/v1/games", afterResponse: { res async throws in
                #expect(res.status == .ok)
                #expect(try res.content.decode([GameDto].self).map(\.title) == ["Azul", "Catan"])
            })
        }
    }

    @Test("La búsqueda ignora mayúsculas y tildes")
    func searchIgnoresCaseAndAccents() async throws {
        try await withTestApplication { app in
            try await Game(title: "Catán").create(on: app.db)
            try await Game(title: "Azul").create(on: app.db)
            try await app.testing().test(.GET, "api/v1/games/search?name=catan", afterResponse: { res async throws in
                #expect(res.status == .ok)
                #expect(try res.content.decode([GameDto].self).map(\.title) == ["Catán"])
            })
        }
    }

    @Test("La búsqueda requiere el parámetro name")
    func searchRequiresName() async throws {
        try await withTestApplication { app in
            try await app.testing().test(.GET, "api/v1/games/search", afterResponse: { res async in
                #expect(res.status == .badRequest)
            })
        }
    }

    @Test("El detalle devuelve el juego o un 404 si no existe")
    func gameDetailAndMissingGame() async throws {
        try await withTestApplication { app in
            let game = Game(title: "Azul", minPlayers: 2, maxPlayers: 4)
            try await game.create(on: app.db)
            let id = try game.requireID()
            try await app.testing().test(.GET, "api/v1/games/\(id)", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let dto = try res.content.decode(GameDto.self)
                #expect(dto.id == id)
                #expect(dto.title == "Azul")
                #expect(dto.minPlayers == 2)
                #expect(dto.maxPlayers == 4)
            })
            try await app.testing().test(.GET, "api/v1/games/\(UUID())", afterResponse: { res async in
                #expect(res.status == .notFound)
            })
        }
    }
}
