import Foundation

struct Recipe: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var category: String
    var ingredients: [RecipeIngredient]
    var steps: [RecipeStep]
    var isFavorite: Bool = false
    var prepTime: Int = 0
    var cookTime: Int = 0
    var servings: Int = 1
}
