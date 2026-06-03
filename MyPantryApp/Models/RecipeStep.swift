import Foundation

struct RecipeStep: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var notes: String = ""
}
