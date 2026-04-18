import SwiftUI

struct AddRecipeView: View {
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var category = "Breakfast"
    @State private var ingredientsText = ""
    @State private var stepsText = ""

    var onSave: (Recipe) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Recipe Info") {
                    TextField("Recipe Name", text: $name)

                    Picker("Category", selection: $category) {
                        ForEach(recipeCategories, id: \.self) { category in
                            Text(category)
                        }
                    }
                }

                Section("Ingredients") {
                    TextField("Enter each ingredient on a new line", text: $ingredientsText, axis: .vertical)
                        .lineLimit(5...10)
                }

                Section("Method") {
                    TextField("Enter each step on a new line", text: $stepsText, axis: .vertical)
                        .lineLimit(5...10)
                }
            }
            .navigationTitle("Add Recipe")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let ingredients = ingredientsText
                            .split(separator: "\n")
                            .map { line in
                                RecipeIngredient(name: String(line).trimmingCharacters(in: .whitespaces))
                            }

                        let steps = stepsText
                            .split(separator: "\n")
                            .map { String($0) }

                        let newRecipe = Recipe(
                            name: name,
                            category: category,
                            ingredients: ingredients,
                            steps: steps
                        )

                        onSave(newRecipe)
                        dismiss()
                    }
                    .disabled(name.isEmpty || category.isEmpty)
                }
            }
        }
    }
}
