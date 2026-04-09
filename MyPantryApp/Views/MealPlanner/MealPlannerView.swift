import SwiftUI

struct MealPlannerView: View {
    @State private var mealPlan: [MealPlanDay] = []
    @State private var recipes: [Recipe] = []

    var body: some View {
        VStack(spacing: 12) {
            Button {
                addWeekIngredientsToShoppingList()
            } label: {
                Label("Add Week’s Ingredients to Shopping List", systemImage: "cart.badge.plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .padding(.horizontal)

            List {
            ForEach($mealPlan) { $dayPlan in
                Section(dayPlan.day) {
                    Picker("Recipe", selection: $dayPlan.recipeName) {
                        Text("None").tag("")

                        ForEach(recipes) { recipe in
                            Text(recipe.name).tag(recipe.name)
                        }
                    }
                }
            }
            }
        }
        .navigationTitle("Meal Planner")
        .onAppear {
            mealPlan = StorageService.loadMealPlan()
            recipes = StorageService.loadRecipes().sorted { $0.name < $1.name }
        }
        .onChange(of: mealPlan) {
            StorageService.saveMealPlan(mealPlan)
        }
    }
    
    func addWeekIngredientsToShoppingList() {
        var currentShoppingItems = StorageService.loadShoppingItems()

        var existingNames = Set(
            currentShoppingItems.map {
                $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            }
        )

        let plannedRecipeNames = mealPlan
            .map { $0.recipeName }
            .filter { !$0.isEmpty }

        let plannedRecipes = recipes.filter { plannedRecipeNames.contains($0.name) }

        var newItems: [ShoppingItem] = []

        for ingredient in plannedRecipes.flatMap({ $0.ingredients }).filter({ !$0.isChecked }) {
            let cleanedIngredient = ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let normalizedName = cleanedIngredient.lowercased()

            guard !existingNames.contains(normalizedName) else { continue }

            newItems.append(
                ShoppingItem(
                    name: cleanedIngredient,
                    quantity: "",
                    category: "Other"
                )
            )

            existingNames.insert(normalizedName)
        }

        currentShoppingItems.append(contentsOf: newItems)
        StorageService.saveShoppingItems(currentShoppingItems)
    }
}
