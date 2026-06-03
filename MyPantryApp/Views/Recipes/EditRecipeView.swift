import SwiftUI

struct EditRecipeView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var recipe: Recipe

    @State private var name = ""
    @State private var category = "Dinner"
    @State private var editableSteps: [RecipeStep] = []

    @State private var prepTime = ""
    @State private var cookTime = ""
    @State private var servings = ""
    @State private var editableIngredients: [RecipeIngredient] = []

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

                    LabeledContent("Prep time (min)") {
                        TextField("", text: $prepTime)
                            .keyboardType(.numberPad)
                            .frame(width: 60)
                            .multilineTextAlignment(.trailing)
                    }

                    LabeledContent("Cook time (min)") {
                        TextField("", text: $cookTime)
                            .keyboardType(.numberPad)
                            .frame(width: 60)
                            .multilineTextAlignment(.trailing)
                    }

                    LabeledContent("Serves") {
                        TextField("", text: $servings)
                            .keyboardType(.numberPad)
                            .frame(width: 60)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("Ingredients") {
                    ForEach($editableIngredients) { $ingredient in
                        VStack(alignment: .leading, spacing: 10) {
                            TextField("Ingredient name", text: $ingredient.name)

                            TextField("Quantity", text: $ingredient.quantity)

                            Picker("Category", selection: $ingredient.category) {
                                Text("None").tag("")
                                Text("Main").tag("Main")
                                Text("Side").tag("Side")
                                Text("Sauce").tag("Sauce")
                                Text("Topping").tag("Topping")
                            }

                            TextField("Notes (optional)", text: $ingredient.notes, axis: .vertical)
                                .lineLimit(2...4)
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete { offsets in
                        editableIngredients.remove(atOffsets: offsets)
                    }

                    Button {
                        editableIngredients.append(
                            RecipeIngredient(
                                name: "",
                                quantity: "",
                                category: "",
                                isChecked: false
                            )
                        )
                    } label: {
                        Label("Add Ingredient", systemImage: "plus")
                    }
                }

                Section("Method") {
                    ForEach($editableSteps) { $step in
                        VStack(alignment: .leading, spacing: 10) {
                            TextField("Step", text: $step.text, axis: .vertical)
                                .lineLimit(2...5)

                            TextField("Notes (optional)", text: $step.notes, axis: .vertical)
                                .lineLimit(2...4)
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete { offsets in
                        editableSteps.remove(atOffsets: offsets)
                    }

                    Button {
                        editableSteps.append(
                            RecipeStep(
                                text: "",
                                notes: ""
                            )
                        )
                    } label: {
                        Label("Add Step", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("Edit Recipe")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                }
            }
            .onAppear {
                loadRecipeIntoForm()
            }
        }
    }

    private func loadRecipeIntoForm() {
        name = recipe.name
        category = recipe.category
        editableIngredients = recipe.ingredients
        editableSteps = recipe.steps

        prepTime = recipe.prepTime == 0 ? "" : String(recipe.prepTime)
        cookTime = recipe.cookTime == 0 ? "" : String(recipe.cookTime)
        servings = String(recipe.servings)
    }

    private func saveChanges() {

        recipe.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        recipe.category = category
        recipe.ingredients = editableIngredients
            .map { ingredient in
                RecipeIngredient(
                    id: ingredient.id,
                    name: ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines),
                    quantity: ingredient.quantity.trimmingCharacters(in: .whitespacesAndNewlines),
                    category: ingredient.category,
                    notes: ingredient.notes.trimmingCharacters(in: .whitespacesAndNewlines),
                    isChecked: ingredient.isChecked
                )
            }
            .filter { !$0.name.isEmpty }

        recipe.steps = editableSteps
            .map { step in
                RecipeStep(
                    id: step.id,
                    text: step.text.trimmingCharacters(in: .whitespacesAndNewlines),
                    notes: step.notes.trimmingCharacters(in: .whitespacesAndNewlines)
                )
            }
            .filter { !$0.text.isEmpty }
        recipe.prepTime = Int(prepTime) ?? 0
        recipe.cookTime = Int(cookTime) ?? 0
        recipe.servings = Int(servings) ?? 1

        dismiss()
    }
}
