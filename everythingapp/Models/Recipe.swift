import Foundation

struct Recipe: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var category: String
    var ingredients: [RecipeIngredient]
    var steps: [String]
    var isFavorite: Bool = false
}


