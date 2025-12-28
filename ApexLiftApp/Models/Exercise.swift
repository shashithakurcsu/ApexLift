import Foundation
import SwiftData

@Model
final class Exercise {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String // "Squat", "Bench", "Deadlift", etc.
    var bodyMapFocus: [String] // ["Quads", "Glutes", "Core"]
    var imageName: String? // Reference to workout image
    var formCues: [String] // ["Keep core braced", "Push through heels"]

    // Tempo notation (e.g., "3010" = 3sec eccentric, 0sec pause, 1sec concentric, 0sec top)
    var defaultTempo: String

    init(
        id: UUID = UUID(),
        name: String,
        category: String,
        bodyMapFocus: [String] = [],
        imageName: String? = nil,
        formCues: [String] = [],
        defaultTempo: String = "2010"
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.bodyMapFocus = bodyMapFocus
        self.imageName = imageName
        self.formCues = formCues
        self.defaultTempo = defaultTempo
    }
}
