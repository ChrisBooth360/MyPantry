import SwiftUI

struct EditRecipeView: View {
    @Binding var recipe: Recipe
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var category = ""
    @State private var ingredientsText = ""
    @State private var stepsText = ""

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
            .navigationTitle("Edit Recipe")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        recipe.name = name
                        recipe.category = category
                        recipe.ingredients = ingredientsText
                            .split(separator: "\n")
                            .map { RecipeIngredient(name: String($0)) }

                        recipe.steps = stepsText
                            .split(separator: "\n")
                            .map { String($0) }

                        dismiss()
                    }
                }
            }
            .onAppear {
                name = recipe.name
                category = recipe.category
                ingredientsText = recipe.ingredients.map { $0.name }.joined(separator: "\n")
                stepsText = recipe.steps.joined(separator: "\n")
            }
        }
    }
}
