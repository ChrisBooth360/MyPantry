import Foundation

struct StorageService {

    // MARK: - Keys
    private static let shoppingKey = "savedShoppingItems"
    private static let pantryKey = "savedPantryItems"
    private static let recipesKey = "savedRecipes"
    private static let mealPlanKey = "savedMealPlan"

    // MARK: - Shopping Items
    static func saveShoppingItems(_ items: [ShoppingItem]) {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: shoppingKey)
        }
    }

    static func loadShoppingItems() -> [ShoppingItem] {
        guard let data = UserDefaults.standard.data(forKey: shoppingKey),
              let decoded = try? JSONDecoder().decode([ShoppingItem].self, from: data)
        else {
            return []
        }
        return decoded
    }

    // MARK: - Pantry Items
    static func savePantryItems(_ items: [PantryItem]) {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: pantryKey)
        }
    }

    static func loadPantryItems() -> [PantryItem] {
        guard let data = UserDefaults.standard.data(forKey: pantryKey),
              let decoded = try? JSONDecoder().decode([PantryItem].self, from: data)
        else {
            return []
        }
        return decoded
    }

    // MARK: - Recipes
    static func saveRecipes(_ recipes: [Recipe]) {
        if let encoded = try? JSONEncoder().encode(recipes) {
            UserDefaults.standard.set(encoded, forKey: recipesKey)
        }
    }

    static func loadRecipes() -> [Recipe] {
        guard let data = UserDefaults.standard.data(forKey: recipesKey),
              let decoded = try? JSONDecoder().decode([Recipe].self, from: data)
        else {
            return []
        }
        return decoded
    }

    // MARK: - Meal Plan
    static func saveMealPlan(_ mealPlan: [MealPlanDay]) {
        if let encoded = try? JSONEncoder().encode(mealPlan) {
            UserDefaults.standard.set(encoded, forKey: mealPlanKey)
        }
    }

    static func loadMealPlan() -> [MealPlanDay] {
        guard let data = UserDefaults.standard.data(forKey: mealPlanKey),
              let decoded = try? JSONDecoder().decode([MealPlanDay].self, from: data)
        else {
            return []
        }
        return decoded
    }
}
