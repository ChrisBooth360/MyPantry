import SwiftUI

struct RecipeDetailView: View {
    @Binding var recipe: Recipe
    @State private var showingEditRecipe = false
    @State private var showingShoppingAlert = false
    @State private var shoppingAlertMessage = ""
    @State private var selectedIngredient: RecipeIngredient?

    var missingCount: Int {
        recipe.ingredients.filter { !$0.isChecked }.count
    }
    
    var groupedIngredients: [(category: String, items: [RecipeIngredient])] {
        let categories = ["Main", "Side", "Sauce", "Topping", ""]

        return categories.compactMap { category in
            let items = recipe.ingredients.filter { $0.category == category }
            return items.isEmpty ? nil : (category, items)
        }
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

                    ForEach(groupedIngredients, id: \.category) { group in
                        VStack(alignment: .leading, spacing: 8) {
                            
                            // CATEGORY HEADER
                            if !group.category.isEmpty {
                                Text(group.category.uppercased())
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.secondary)
                                    .padding(.top, 8)
                            }

                            // ITEMS
                            ForEach(group.items) { item in
                                if let index = recipe.ingredients.firstIndex(where: { $0.id == item.id }) {
                                    let binding = $recipe.ingredients[index]

                                    HStack {
                                        Button {
                                            binding.isChecked.wrappedValue.toggle()
                                        } label: {
                                            Image(systemName: binding.isChecked.wrappedValue ? "checkmark.circle.fill" : "circle")
                                                .foregroundColor(binding.isChecked.wrappedValue ? .green : .secondary)
                                        }
                                        .buttonStyle(.plain)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(binding.name.wrappedValue)
                                                .strikethrough(binding.isChecked.wrappedValue)
                                                .foregroundColor(binding.isChecked.wrappedValue ? .secondary : .primary)

                                            if !binding.quantity.wrappedValue.isEmpty {
                                                Text(binding.quantity.wrappedValue)
                                                    .font(.subheadline)
                                                    .foregroundColor(.secondary)
                                            }
                                        }

                                        Spacer()
                                    }
                                    .padding(.vertical, 6)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedIngredient = binding.wrappedValue
                                    }
                                }
                            }
                        }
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
        .sheet(item: $selectedIngredient) { ingredient in
            if let index = recipe.ingredients.firstIndex(where: { $0.id == ingredient.id }) {
                EditRecipeIngredientView(ingredient: $recipe.ingredients[index])
            }
        }
        .onAppear {
            autoCheckPantryIngredients()
        }
        .onChange(of: recipe.ingredients) {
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

        let pantryNormalized = pantryItems.map {
            normalizeIngredientName($0.name)
        }

        var updatedIngredients = recipe.ingredients

        for index in updatedIngredients.indices {
            let ingredientName = normalizeIngredientName(updatedIngredients[index].name)

            let matchFound = pantryNormalized.contains { pantry in
                pantry == ingredientName ||
                pantry.contains(ingredientName) ||
                ingredientName.contains(pantry)
            }

            updatedIngredients[index].isChecked = matchFound
        }

        // Only assign once (prevents UI weirdness)
        recipe.ingredients = updatedIngredients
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
