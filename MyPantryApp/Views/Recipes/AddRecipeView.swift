import SwiftUI

struct AddRecipeView: View {
    @Environment(\.dismiss) private var dismiss

    var onSave: (Recipe) -> Void

    @State private var name = ""
    @State private var category = "Dinner"
    @State private var ingredientsText = ""
    @State private var stepsText = ""

    @State private var prepTime = ""
    @State private var cookTime = ""
    @State private var servings = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Recipe name", text: $name)

                    Picker("Category", selection: $category) {
                        ForEach(recipeCategories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                }

                Section("Details") {
                    TextField("Prep time (minutes)", text: $prepTime)
                        .keyboardType(.numberPad)

                    TextField("Cook time (minutes)", text: $cookTime)
                        .keyboardType(.numberPad)

                    TextField("Servings", text: $servings)
                        .keyboardType(.numberPad)
                }

                Section("Ingredients") {
                    Text("Enter one ingredient per line")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    TextEditor(text: $ingredientsText)
                        .frame(minHeight: 120)
                }

                Section("Method") {
                    Text("Enter one step per line")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    TextEditor(text: $stepsText)
                        .frame(minHeight: 140)
                }
            }
            .navigationTitle("Add Recipe")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveRecipe()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func saveRecipe() {
        let ingredientLines = ingredientsText
            .split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { RecipeIngredient(name: $0) }

        let stepLines = stepsText
            .split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let recipe = Recipe(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            ingredients: ingredientLines,
            steps: stepLines.map { RecipeStep(text: $0) },
            isFavorite: false,
            prepTime: Int(prepTime) ?? 0,
            cookTime: Int(cookTime) ?? 0,
            servings: Int(servings) ?? 1
        )

        onSave(recipe)
        dismiss()
    }
}
