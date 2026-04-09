import Foundation

struct PantryItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var quantity: String
    var category: String
}
