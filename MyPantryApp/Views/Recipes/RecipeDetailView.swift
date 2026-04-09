import SwiftUI

struct RecipeDetailView: View {
    @Binding var recipe: Recipe
    @State private var showingEditRecipe = false
    @State private var showingShoppingAlert = false
    @State private var shoppingAlertMessage = ""

    var missingCount: Int {
        recipe.ingredients.filter { !$0.isChecked }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(recipe.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text(recipe.category)
                    .font(.headline)
                    .foregroundColor(.secondary)

                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Ingredients")
                        .font(.title2)
                        .fontWeight(.semibold)

                    if missingCount == 0 {
                        Label("Ready to make", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.subheadline)
                    } else {
                        Label(
                            "\(missingCount) missing ingredient\(missingCount == 1 ? "" : "s")",
                            systemImage: "cart.badge.plus"
                        )
                        .foregroundColor(.orange)
                        .font(.subheadline)
                    }

                    ForEach($recipe.ingredients) { $ingredient in
                        Button {
                            ingredient.isChecked.toggle()
                        } label: {
                            HStack {
                                Image(systemName: ingredient.isChecked ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(ingredient.isChecked ? .green : .secondary)

                                Text(ingredient.name)
                                    .strikethrough(ingredient.isChecked)
                                    .foregroundColor(ingredient.isChecked ? .secondary : .primary)

                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        addIngredientsToShoppingList()
                    } label: {
                        Label("Add Missing Ingredients to Shopping List", systemImage: "cart.badge.plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }

                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Method")
                        .font(.title2)
                        .fontWeight(.semibold)

                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                        Text("\(index + 1). \(step)")
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Recipe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    recipe.isFavorite.toggle()
                } label: {
                    Image(systemName: recipe.isFavorite ? "star.fill" : "star")
                }

                Button("Edit") {
                    showingEditRecipe = true
                }
            }
        }
        .sheet(isPresented: $showingEditRecipe) {
            EditRecipeView(recipe: $recipe)
        }
        .onAppear {
            autoCheckPantryIngredients()
        }
        .alert("Shopping List Updated", isPresented: $showingShoppingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(shoppingAlertMessage)
        }
    }

    func autoCheckPantryIngredients() {
        let pantryItems = StorageService.loadPantryItems()
        let pantryNames = pantryItems.map { normalizeIngredientName($0.name) }

        for index in recipe.ingredients.indices {
            let ingredientName = normalizeIngredientName(recipe.ingredients[index].name)

            let matchFound = pantryNames.contains { pantryName in
                pantryName == ingredientName ||
                pantryName.contains(ingredientName) ||
                ingredientName.contains(pantryName)
            }

            recipe.ingredients[index].isChecked = matchFound
        }
    }

    func addIngredientsToShoppingList() {
        var currentShoppingItems = StorageService.loadShoppingItems()

        let existingNames = currentShoppingItems.map {
            normalizeIngredientName($0.name)
        }

        let newItems = recipe.ingredients
            .filter { !$0.isChecked }
            .compactMap { ingredient -> ShoppingItem? in
                let cleanedIngredient = ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines)
                let normalizedIngredient = normalizeIngredientName(cleanedIngredient)

                guard !existingNames.contains(normalizedIngredient) else {
                    return nil
                }

                return ShoppingItem(
                    name: cleanedIngredient,
                    quantity: "",
                    category: "Other"
                )
            }

        currentShoppingItems.append(contentsOf: newItems)
        StorageService.saveShoppingItems(currentShoppingItems)

        if newItems.isEmpty {
            shoppingAlertMessage = "Everything missing from this recipe is already on your shopping list."
        } else if newItems.count == 1 {
            shoppingAlertMessage = "1 ingredient was added to your shopping list."
        } else {
            shoppingAlertMessage = "\(newItems.count) ingredients were added to your shopping list."
        }

        showingShoppingAlert = true
    }
}
