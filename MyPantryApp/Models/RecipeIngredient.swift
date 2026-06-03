import Foundation

struct RecipeIngredient: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var quantity: String = ""
    var category: String = ""
    var notes: String = ""
    var isChecked: Bool = false
}
