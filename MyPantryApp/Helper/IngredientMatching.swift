import Foundation

struct IngredientMatching {

    // MARK: - Normalisation

    static func normalize(_ text: String) -> String {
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

    // MARK: - Core matching logic

    static func matches(ingredient: String, pantryItem: String) -> Bool {
        let a = normalize(ingredient)
        let b = normalize(pantryItem)

        return a == b || a.contains(b) || b.contains(a)
    }

    static func isInPantry(_ ingredient: String, pantryItems: [PantryItem]) -> Bool {
        pantryItems.contains {
            matches(ingredient: ingredient, pantryItem: $0.name)
        }
    }

    // MARK: - Recipe helpers

    static func missingIngredients(
        in recipe: Recipe,
        pantryItems: [PantryItem]
    ) -> [RecipeIngredient] {
        recipe.ingredients.filter {
            !isInPantry($0.name, pantryItems: pantryItems)
        }
    }

    static func missingCount(
        in recipe: Recipe,
        pantryItems: [PantryItem]
    ) -> Int {
        missingIngredients(in: recipe, pantryItems: pantryItems).count
    }
}
