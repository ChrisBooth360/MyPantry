import SwiftUI

struct RecipesView: View {
    let initialCategory: String

    @State private var recipes: [Recipe] = []
    @State private var showingAddRecipe = false
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var showFavoritesOnly = false
    @State private var showReadyToMakeOnly = false

    // MARK: - Categories

    var categories: [String] {
        ["All"] + recipeCategories.filter { category in
            recipes.contains { $0.category == category }
        }
    }

    // MARK: - Filtering

    var filteredRecipes: [Recipe] {
        recipes
            .filter { recipe in
                let matchesSearch =
                    searchText.isEmpty ||
                    recipe.name.localizedCaseInsensitiveContains(searchText)

                let matchesCategory =
                    selectedCategory == "All" ||
                    recipe.category == selectedCategory

                let matchesFavorite =
                    !showFavoritesOnly ||
                    recipe.isFavorite

                let matchesReadyToMake =
                    !showReadyToMakeOnly ||
                    IngredientMatching.missingCount(
                        in: recipe,
                        pantryItems: StorageService.loadPantryItems()
                    ) == 0

                return matchesSearch &&
                       matchesCategory &&
                       matchesFavorite &&
                       matchesReadyToMake
            }
            .sorted { first, second in
                let firstIndex = recipeCategories.firstIndex(of: first.category) ?? recipeCategories.count
                let secondIndex = recipeCategories.firstIndex(of: second.category) ?? recipeCategories.count

                if firstIndex == secondIndex {
                    return first.name < second.name
                } else {
                    return firstIndex < secondIndex
                }
            }
    }

    var groupedRecipes: [(category: String, recipes: [Recipe])] {
        categories.compactMap { category in
            let recipesInCategory = filteredRecipes.filter { $0.category == category }
            return recipesInCategory.isEmpty ? nil : (category, recipesInCategory)
        }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {

                // Category Picker
                Picker("Category", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Filters
                VStack(spacing: 8) {
                    Toggle(isOn: $showFavoritesOnly) {
                        Label("Show Favorites Only", systemImage: "star.fill")
                    }

                    Toggle(isOn: $showReadyToMakeOnly) {
                        Label("Ready to Make Only", systemImage: "checkmark.circle.fill")
                    }
                }
                .padding(.horizontal)

                // List
                List {
                    ForEach(groupedRecipes, id: \.category) { group in
                        Section(group.category) {

                            ForEach(group.recipes) { recipe in

                                let missingCount = IngredientMatching.missingCount(
                                    in: recipe,
                                    pantryItems: StorageService.loadPantryItems()
                                )

                                NavigationLink(
                                    destination: RecipeDetailView(recipe: binding(for: recipe))
                                ) {
                                    RecipeRow(
                                        recipe: recipe,
                                        missingCount: missingCount
                                    )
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
        }
        .onChange(of: recipes) {
            saveRecipesToStorage()
        }
    }

    // MARK: - Actions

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

    // MARK: - Persistence

    func saveRecipesToStorage() {
        StorageService.saveRecipes(recipes)
    }

    func loadRecipes() {
        recipes = StorageService.loadRecipes()

        if recipes.isEmpty {
            loadStarterRecipes()
        }
    }

    // MARK: - Starter Data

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
                    RecipeStep(text: "Boil the pasta."),
                    RecipeStep(text: "Cook the onion in a pan."),
                    RecipeStep(text: "Add chicken and cook through."),
                    RecipeStep(text: "Pour in cream and garlic."),
                    RecipeStep(text: "Mix with pasta and serve.")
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
                    RecipeStep(text: "Mash the bananas."),
                    RecipeStep(text: "Mix all ingredients together."),
                    RecipeStep(text: "Spoon into muffin tray."),
                    RecipeStep(text: "Bake until golden.")
                ]
            )
        ]
    }
}

// MARK: - Row View

struct RecipeRow: View {
    let recipe: Recipe
    let missingCount: Int

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {

                Text(recipe.name)
                    .font(.headline)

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
    }
}
