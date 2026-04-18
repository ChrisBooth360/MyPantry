import Foundation

func normalizeIngredientName(_ text: String) -> String {
    let units = [
        "g","kg","ml","l","tbsp","tsp","cup","cups",
        "oz","lb","clove","cloves","slice","slices",
        "can","cans","packet","packets","bunch","bunches"
    ]

    let cleaned = text
        .lowercased()
        .replacingOccurrences(of: ",", with: "")
        .replacingOccurrences(of: ".", with: "")
        .replacingOccurrences(of: "(", with: "")
        .replacingOccurrences(of: ")", with: "")

    let words = cleaned.split(separator: " ").map { String($0) }

    let filtered = words.filter { word in
        if Double(word) != nil { return false }
        if word.rangeOfCharacter(from: .decimalDigits) != nil { return false }
        if units.contains(word) { return false }
        return true
    }

    let singular = filtered.map { word -> String in
        if word.hasSuffix("es") && word.count > 3 {
            return String(word.dropLast(2))
        } else if word.hasSuffix("s") && word.count > 2 {
            return String(word.dropLast())
        }
        return word
    }

    return singular.joined(separator: " ").trimmingCharacters(in: .whitespaces)
}

func missingIngredientCount(for recipe: Recipe) -> Int {
    let pantryItems = StorageService.loadPantryItems()
    let pantryNormalized = pantryItems.map {
        normalizeIngredientName($0.name)
    }

    return recipe.ingredients.filter { ingredient in
        let normalized = normalizeIngredientName(ingredient.name)

        let found = pantryNormalized.contains {
            $0 == normalized ||
            $0.contains(normalized) ||
            normalized.contains($0)
        }

        return !found
    }.count
}

func missingIngredients(for recipe: Recipe) -> [String] {
    let pantryItems = StorageService.loadPantryItems()
    let pantryNormalized = pantryItems.map {
        normalizeIngredientName($0.name)
    }

    return recipe.ingredients.compactMap { ingredient in
        let normalized = normalizeIngredientName(ingredient.name)

        let found = pantryNormalized.contains {
            $0 == normalized ||
            $0.contains(normalized) ||
            normalized.contains($0)
        }

        return found ? nil : ingredient.name
    }
}
