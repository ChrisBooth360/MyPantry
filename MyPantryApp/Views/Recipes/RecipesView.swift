import SwiftUI

struct RecipesView: View {
    let initialCategory: String
    
    @State private var recipes: [Recipe] = []
    @State private var showingAddRecipe = false
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var showFavoritesOnly = false
    @State private var showReadyToMakeOnly = false
    
    var categories: [String] {
        ["All"] + recipeCategories.filter { category in
            recipes.contains { $0.category == category }
        }
    }
    
    var filteredRecipes: [Recipe] {
        recipes
            .filter { recipe in
                let matchesSearch = searchText.isEmpty || recipe.name.localizedCaseInsensitiveContains(searchText)
                let matchesCategory = selectedCategory == "All" || recipe.category == selectedCategory
                let matchesFavorite = !showFavoritesOnly || recipe.isFavorite
                let matchesReadyToMake = !showReadyToMakeOnly || missingIngredientCount(for: recipe) == 0

                return matchesSearch && matchesCategory && matchesFavorite && matchesReadyToMake
            }
            .sorted { first, second in
                let firstCategoryIndex = recipeCategories.firstIndex(of: first.category) ?? recipeCategories.count
                let secondCategoryIndex = recipeCategories.firstIndex(of: second.category) ?? recipeCategories.count

                if firstCategoryIndex == secondCategoryIndex {
                    return first.name < second.name
                } else {
                    return firstCategoryIndex < secondCategoryIndex
                }
            }
    }
    var groupedRecipes: [(category: String, recipes: [Recipe])] {
        categories.compactMap { category in
            let recipesInCategory = filteredRecipes.filter { $0.category == category }
            return recipesInCategory.isEmpty ? nil : (category, recipesInCategory)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Category", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                VStack(spacing: 8) {
                    Toggle(isOn: $showFavoritesOnly) {
                        Label("Show Favorites Only", systemImage: "star.fill")
                    }

                    Toggle(isOn: $showReadyToMakeOnly) {
                        Label("Ready to Make Only", systemImage: "checkmark.circle.fill")
                    }
                }
                .padding(.horizontal)

                List {
                    ForEach(groupedRecipes, id: \.category) { group in
                        Section(group.category) {
                            ForEach(group.recipes) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: binding(for: recipe))) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(recipe.name)
                                                .font(.headline)

                                            let missingCount = missingIngredientCount(for: recipe)

                                            if missingCount == 0 {
                                                Text("Ready to make")
                                                    .font(.subheadline)
                                                    .foregroundColor(.green)
                                            } else {
                                                Text("Missing \(missingCount) ingredient\(missingCount == 1 ? "" : "s")")
                                                    .font(.subheadline)
                                                    .foregroundColor(.orange)
                                            }
                                        }

                                        Spacer()

                                        if recipe.isFavorite {
                                            Image(systemName: "star.fill")
                                                .foregroundColor(.yellow)
                                        }
                                    }
                                    .padding(.vertical, 6)
                                    .padding(.vertical, 6)
                                }
                            }
                            .onDelete { offsets in
                                deleteGroupedRecipes(offsets: offsets, recipes: group.recipes)
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Recipes")
            .toolbar {
                Button {
                    showingAddRecipe = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddRecipe) {
                AddRecipeView { newRecipe in
                    recipes.append(newRecipe)
                }
            }
            .searchable(text: $searchText, prompt: "Search recipes")
        }
        
        .onAppear {
            loadRecipes()
            selectedCategory = initialCategory
        }
        .onChange(of: recipes) {
            saveRecipesToStorage()
        }
    }
    func deleteRecipe(at offsets: IndexSet) {
        recipes.remove(atOffsets: offsets)
        saveRecipesToStorage()
    }
    func deleteGroupedRecipes(offsets: IndexSet, recipes groupRecipes: [Recipe]) {
        for offset in offsets {
            let recipeToDelete = groupRecipes[offset]
            if let index = recipes.firstIndex(of: recipeToDelete) {
                recipes.remove(at: index)
            }
        }
        saveRecipesToStorage()
    }
    func binding(for recipe: Recipe) -> Binding<Recipe> {
        guard let index = recipes.firstIndex(where: { $0.id == recipe.id }) else {
            fatalError("Recipe not found")
        }
        return $recipes[index]
    }
    func loadStarterRecipes() {
        recipes = [
            Recipe(
                name: "Creamy Chicken Pasta",
                category: "Dinner",
                ingredients: [
                    RecipeIngredient(name: "2 chicken breasts"),
                    RecipeIngredient(name: "200g pasta"),
                    RecipeIngredient(name: "1 onion"),
                    RecipeIngredient(name: "1 cup cream"),
                    RecipeIngredient(name: "1 tsp garlic")
                ],
                steps: [
                    "Boil the pasta.",
                    "Cook the onion in a pan.",
                    "Add chicken and cook through.",
                    "Pour in cream and garlic.",
                    "Mix with pasta and serve."
                ]
            ),
            Recipe(
                name: "Banana Oat Muffins",
                category: "Breakfast",
                ingredients: [
                    RecipeIngredient(name: "2 bananas"),
                    RecipeIngredient(name: "1 cup oats"),
                    RecipeIngredient(name: "2 eggs"),
                    RecipeIngredient(name: "1 tsp cinnamon")
                ],
                steps: [
                    "Mash the bananas.",
                    "Mix all ingredients together.",
                    "Spoon into muffin tray.",
                    "Bake until golden."
                ]
            )
        ]
    }
    func saveRecipesToStorage() {
        StorageService.saveRecipes(recipes)
    }

    func loadRecipes() {
        if let savedData = UserDefaults.standard.data(forKey: "savedRecipes"),
           let decoded = try? JSONDecoder().decode([Recipe].self, from: savedData) {
            recipes = decoded
        } else {
            loadStarterRecipes()
        }
    }
    func isIngredientInPantry(_ ingredient: RecipeIngredient) -> Bool {
        let pantryItems = StorageService.loadPantryItems()
        let pantryNormalized = pantryItems.map {
            normalizeIngredientName($0.name)
        }

        let normalized = normalizeIngredientName(ingredient.name)

        return pantryNormalized.contains {
            $0 == normalized ||
            $0.contains(normalized) ||
            normalized.contains($0)
        }
    }
}
