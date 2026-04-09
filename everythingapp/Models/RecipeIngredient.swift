import Foundation

struct RecipeIngredient: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var isChecked: Bool = false
}
