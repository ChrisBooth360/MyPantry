import Foundation

struct MealPlanDay: Identifiable, Codable, Equatable {
    var id = UUID()
    var day: String
    var recipeName: String
}
