import Foundation

func normalizeIngredientName(_ text: String) -> String {
    let units = [
        "g", "kg", "ml", "l", "tbsp", "tsp", "cup", "cups",
        "oz", "lb", "clove", "cloves", "slice", "slices",
        "can", "cans", "packet", "packets", "bunch", "bunches"
    ]

    let cleaned = text
        .lowercased()
        .replacingOccurrences(of: ",", with: "")
        .replacingOccurrences(of: ".", with: "")
        .replacingOccurrences(of: "(", with: "")
        .replacingOccurrences(of: ")", with: "")

    let words = cleaned.split(separator: " ").map { String($0) }

    let filteredWords = words.filter { word in
        if Double(word) != nil { return false }
        if word.rangeOfCharacter(from: .decimalDigits) != nil { return false }
        if units.contains(word) { return false }
        return true
    }

    let singularWords = filteredWords.map { word in
        if word.hasSuffix("es") && word.count > 3 {
            return String(word.dropLast(2))
        } else if word.hasSuffix("s") && word.count > 2 {
            return String(word.dropLast())
        } else {
            return word
        }
    }

    return singularWords.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
}

func missingIngredientCount(for recipe: Recipe) -> Int {
    let pantryItems = StorageService.loadPantryItems()
    let pantryNames = pantryItems.map { normalizeIngredientName($0.name) }

    let missingIngredients = recipe.ingredients.filter { ingredient in
        let normalizedIngredient = normalizeIngredientName(ingredient.name)

        let foundInPantry = pantryNames.contains { pantryName in
            pantryName == normalizedIngredient ||
            pantryName.contains(normalizedIngredient) ||
            normalizedIngredient.contains(pantryName)
        }

        return !foundInPantry
    }

    return missingIngredients.count
}

func missingIngredients(for recipe: Recipe) -> [String] {
    let pantryItems = StorageService.loadPantryItems()
    let pantryNames = pantryItems.map { normalizeIngredientName($0.name) }

    return recipe.ingredients.compactMap { ingredient in
        let normalizedIngredient = normalizeIngredientName(ingredient.name)

        let foundInPantry = pantryNames.contains { pantryName in
            pantryName == normalizedIngredient ||
            pantryName.contains(normalizedIngredient) ||
            normalizedIngredient.contains(pantryName)
        }

        return foundInPantry ? nil : ingredient.name
    }
}
