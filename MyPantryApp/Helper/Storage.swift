import Foundation

func saveShoppingItems(_ items: [ShoppingItem]) {
    if let encoded = try? JSONEncoder().encode(items) {
        UserDefaults.standard.set(encoded, forKey: "savedShoppingItems")
    }
}

func loadShoppingItems() -> [ShoppingItem] {
    if let savedData = UserDefaults.standard.data(forKey: "savedShoppingItems"),
       let decoded = try? JSONDecoder().decode([ShoppingItem].self, from: savedData) {
        return decoded
    }
    return []
}

func saveMealPlan(_ mealPlan: [MealPlanDay]) {
    if let encoded = try? JSONEncoder().encode(mealPlan) {
        UserDefaults.standard.set(encoded, forKey: "savedMealPlan")
    }
}

func loadMealPlan() -> [MealPlanDay] {
    if let savedData = UserDefaults.standard.data(forKey: "savedMealPlan"),
       let decoded = try? JSONDecoder().decode([MealPlanDay].self, from: savedData) {
        return decoded
    }

    return weekDays.map { MealPlanDay(day: $0, recipeName: "") }
}

func loadSavedRecipes() -> [Recipe] {
    if let savedData = UserDefaults.standard.data(forKey: "savedRecipes"),
       let decoded = try? JSONDecoder().decode([Recipe].self, from: savedData) {
        return decoded
    }
    return []
}

func saveRecipes(_ recipes: [Recipe]) {
    if let encoded = try? JSONEncoder().encode(recipes) {
        UserDefaults.standard.set(encoded, forKey: "savedRecipes")
    }
}

func savePantryItems(_ items: [PantryItem]) {
    if let encoded = try? JSONEncoder().encode(items) {
        UserDefaults.standard.set(encoded, forKey: "savedPantryItems")
    }
}

func loadPantryItems() -> [PantryItem] {
    if let savedData = UserDefaults.standard.data(forKey: "savedPantryItems"),
       let decoded = try? JSONDecoder().decode([PantryItem].self, from: savedData) {
        return decoded
    }
    return []
}
