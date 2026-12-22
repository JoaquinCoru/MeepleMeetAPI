import Foundation
import Testing
@testable import MeepleMeetAPI

struct GameTests {
    @Test("Convierte un juego a su DTO con todos sus campos")
    func convertsGameToDTO() throws {
        let id = UUID()
        let game = Game(
            id: id,
            title: "Catan",
            description: "Juego de estrategia",
            minPlayers: 3,
            maxPlayers: 4,
            durationMinutes: 90,
            rulesURL: "https://example.com/rules",
            image: "https://example.com/catan.png"
        )

        let dto = try game.toDto()
        #expect(dto.id == id)
        #expect(dto.title == "Catan")
        #expect(dto.description == "Juego de estrategia")
        #expect(dto.minPlayers == 3)
        #expect(dto.maxPlayers == 4)
        #expect(dto.durationMinutes == 90)
        #expect(dto.rulesURL == "https://example.com/rules")
        #expect(dto.image == "https://example.com/catan.png")
    }

    @Test("Conserva los campos opcionales ausentes")
    func preservesMissingOptionalFields() throws {
        let game = Game(id: UUID(), title: "Juego sin ficha completa")
        let dto = try game.toDto()
        #expect(dto.description == nil)
        #expect(dto.minPlayers == nil)
        #expect(dto.maxPlayers == nil)
        #expect(dto.durationMinutes == nil)
        #expect(dto.rulesURL == nil)
        #expect(dto.image == nil)
    }

    @Test("La conversión falla si el juego no tiene identificador")
    func requiresIDForDTO() {
        let game = Game(title: "Catan")
        #expect(throws: (any Error).self) {
            try game.toDto()
        }
    }
}
