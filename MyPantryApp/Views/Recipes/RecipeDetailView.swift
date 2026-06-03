import SwiftUI

struct RecipeDetailView: View {
    @Binding var recipe: Recipe

    @State private var showingEditRecipe = false
    @State private var showingShoppingAlert = false
    @State private var shoppingAlertMessage = ""
    @State private var selectedIngredient: RecipeIngredient?
    @State private var selectedStep: RecipeStep?
    @State private var expandedStepNotes: Set<UUID> = []
    @State private var expandedIngredientNotes: Set<UUID> = []
    

    // MARK: - Computed

    var missingCount: Int {
        let pantry = StorageService.loadPantryItems()
        return IngredientMatching.missingCount(in: recipe, pantryItems: pantry)
    }

    var groupedIngredients: [(category: String, items: [RecipeIngredient])] {
        let categories = ["Main", "Side", "Sauce", "Topping", ""]

        return categories.compactMap { category in
            let items = recipe.ingredients.filter { $0.category == category }
            return items.isEmpty ? nil : (category, items)
        }
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                headerSection

                ingredientsSection

                methodSection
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
        .sheet(item: $selectedStep) { step in
            if let index = recipe.steps.firstIndex(where: { $0.id == step.id }) {
                EditRecipeStepView(step: $recipe.steps[index])
            }
        }
        .alert("Shopping List Updated", isPresented: $showingShoppingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(shoppingAlertMessage)
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            

            Text(recipe.name)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(recipe.category)
                .font(.headline)
                .foregroundColor(.secondary)
            
            if !metaLine.isEmpty {
                Text(metaLine)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider()
        }
    }
    
    private var metaLine: String {
        var parts: [String] = []

        if recipe.prepTime > 0 {
            parts.append("\(recipe.prepTime)m prep")
        }

        if recipe.cookTime > 0 {
            parts.append("\(recipe.cookTime)m cook")
        }

        if recipe.servings > 0 {
            parts.append("Serves \(recipe.servings)")
        }

        return parts.joined(separator: " • ")
    }

    private var ingredientsSection: some View {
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

                    if !group.category.isEmpty {
                        Text(group.category.uppercased())
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }

                    ForEach(group.items) { item in
                        IngredientRow(
                            item: item,
                            isChecked: item.isChecked,
                            isInPantry: IngredientMatching.isInPantry(
                                item.name,
                                pantryItems: StorageService.loadPantryItems()
                            ),
                            isNoteExpanded: expandedIngredientNotes.contains(item.id),
                            toggle: {
                                toggleIngredient(item)
                            },
                            toggleNotes: {
                                withAnimation {
                                    toggleIngredientNotes(item)
                                }
                            },
                            onTap: {
                                selectedIngredient = item
                            }
                        )
                    }
                }
            }

            addToShoppingButton
        }
    }

    private var methodSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Divider()

            Text("Method")
                .font(.title2)
                .fontWeight(.semibold)

            ForEach(Array(recipe.steps.enumerated()), id: \.element.id) { index, step in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(index + 1).")
                            .fontWeight(.semibold)

                        Text(step.text)

                        Spacer()

                        if !step.notes.isEmpty {
                            Button {
                                withAnimation {
                                    toggleStepNotes(step)
                                }
                            } label: {
                                Image(systemName: expandedStepNotes.contains(step.id) ? "note.text" : "note.text.badge.plus")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if !step.notes.isEmpty && expandedStepNotes.contains(step.id) {
                        Text(step.notes)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.leading, 24)
                            .transition(.opacity)
                    }
                }
                .padding(.vertical, 4)
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedStep = step
                }
            }
        }
    }

    private var addToShoppingButton: some View {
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

    // MARK: - Logic

    func toggleIngredient(_ ingredient: RecipeIngredient) {
        if let index = recipe.ingredients.firstIndex(where: { $0.id == ingredient.id }) {
            recipe.ingredients[index].isChecked.toggle()
        }
    }

    func addIngredientsToShoppingList() {
        var currentShoppingItems = StorageService.loadShoppingItems()
        let pantryItems = StorageService.loadPantryItems()

        let existingNames = currentShoppingItems.map {
            IngredientMatching.normalize($0.name)
        }

        let newItems = recipe.ingredients
            .filter {
                !IngredientMatching.isInPantry($0.name, pantryItems: pantryItems)
            }
            .compactMap { ingredient -> ShoppingItem? in
                let cleaned = ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines)
                let normalized = IngredientMatching.normalize(cleaned)

                guard !existingNames.contains(normalized) else { return nil }

                return ShoppingItem(
                    name: cleaned,
                    quantity: ingredient.quantity,
                    category: ingredient.category.isEmpty ? "Other" : ingredient.category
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
    
    func toggleStepNotes(_ step: RecipeStep) {
        if expandedStepNotes.contains(step.id) {
            expandedStepNotes.remove(step.id)
        } else {
            expandedStepNotes.insert(step.id)
        }
    }
    
    func toggleIngredientNotes(_ ingredient: RecipeIngredient) {
        if expandedIngredientNotes.contains(ingredient.id) {
            expandedIngredientNotes.remove(ingredient.id)
        } else {
            expandedIngredientNotes.insert(ingredient.id)
        }
    }
}

// MARK: - Row Component

struct IngredientRow: View {
    let item: RecipeIngredient
    let isChecked: Bool
    let isInPantry: Bool
    let isNoteExpanded: Bool
    let toggle: () -> Void
    let toggleNotes: () -> Void
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Button(action: toggle) {
                    Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(isChecked ? .green : .secondary)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .strikethrough(isChecked)
                        .foregroundColor(isChecked ? .secondary : .primary)

                    if !item.quantity.isEmpty {
                        Text(item.quantity)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                HStack(spacing: 10) {
                    if !item.notes.isEmpty {
                        Button(action: toggleNotes) {
                            Image(systemName: isNoteExpanded ? "note.text" : "note.text.badge.plus")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                        .buttonStyle(.plain)
                    }

                    if isInPantry {
                        Image(systemName: "shippingbox.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                            .padding(.top, 2)
                    }
                }
            }

            if !item.notes.isEmpty && isNoteExpanded {
                Text(item.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.leading, 28)
                    .transition(.opacity)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
}

