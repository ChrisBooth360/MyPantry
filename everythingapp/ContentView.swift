import SwiftUI

struct Recipe: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var category: String
    var ingredients: [RecipeIngredient]
    var steps: [String]
    var isFavorite: Bool = false
}

struct ShoppingItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var quantity: String
    var category: String
    var isChecked: Bool = false
}

struct RecipeIngredient: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var isChecked: Bool = false
}

struct MealPlanDay: Identifiable, Codable, Equatable {
    var id = UUID()
    var day: String
    var recipeName: String
}

struct PantryItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var quantity: String
    var category: String
}

let recipeCategories = [
    "Breakfast",
    "Lunch",
    "Dinner",
    "Snack",
    "Dessert",
    "Drink",
    "Side"
]

let shoppingCategories = [
    "Produce",
    "Dairy",
    "Bakery",
    "Meat",
    "Frozen",
    "Pantry",
    "Drinks",
    "Snacks",
    "Other"
]

let weekDays = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday"
]

func saveShoppingItems(_ items: [ShoppingItem]) {
    if let encoded = try? JSONEncoder().encode(items) {
        UserDefaults.standard.set(encoded, forKey: "savedShoppingItems")
    }
}

func loadShoppingItems() -> [ShoppingItem] {
    if let savedData = UserDefaults.standard.data(forKey: "savedShoppingItems"),
       let decoded = try? JSONDecoder().decode([ShoppingItem].self, from: savedData) {
        return decoded
    }
    return []
}

func saveMealPlan(_ mealPlan: [MealPlanDay]) {
    if let encoded = try? JSONEncoder().encode(mealPlan) {
        UserDefaults.standard.set(encoded, forKey: "savedMealPlan")
    }
}

func loadMealPlan() -> [MealPlanDay] {
    if let savedData = UserDefaults.standard.data(forKey: "savedMealPlan"),
       let decoded = try? JSONDecoder().decode([MealPlanDay].self, from: savedData) {
        return decoded
    }

    return weekDays.map { MealPlanDay(day: $0, recipeName: "") }
}

func loadSavedRecipes() -> [Recipe] {
    if let savedData = UserDefaults.standard.data(forKey: "savedRecipes"),
       let decoded = try? JSONDecoder().decode([Recipe].self, from: savedData) {
        return decoded
    }
    return []
}

func savePantryItems(_ items: [PantryItem]) {
    if let encoded = try? JSONEncoder().encode(items) {
        UserDefaults.standard.set(encoded, forKey: "savedPantryItems")
    }
}

func loadPantryItems() -> [PantryItem] {
    if let savedData = UserDefaults.standard.data(forKey: "savedPantryItems"),
       let decoded = try? JSONDecoder().decode([PantryItem].self, from: savedData) {
        return decoded
    }
    return []
}

func normalizeIngredientName(_ text: String) -> String {
    let units = [
        "g", "kg", "ml", "l", "tbsp", "tsp", "cup", "cups",
        "oz", "lb", "clove", "cloves", "slice", "slices",
        "can", "cans", "packet", "packets", "bunch", "bunches"
    ]

    let cleaned = text
        .lowercased()
        .replacingOccurrences(of: ",", with: "")
        .replacingOccurrences(of: ".", with: "")
        .replacingOccurrences(of: "(", with: "")
        .replacingOccurrences(of: ")", with: "")

    let words = cleaned.split(separator: " ").map { String($0) }

    let filteredWords = words.filter { word in
        if Double(word) != nil { return false }                 // remove pure numbers
        if word.rangeOfCharacter(from: .decimalDigits) != nil { return false } // remove 500ml etc
        if units.contains(word) { return false }               // remove units
        return true
    }

    let singularWords = filteredWords.map { word in
        if word.hasSuffix("es") && word.count > 3 {
            return String(word.dropLast(2))
        } else if word.hasSuffix("s") && word.count > 2 {
            return String(word.dropLast())
        } else {
            return word
        }
    }

    return singularWords.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
}

func missingIngredientCount(for recipe: Recipe) -> Int {
    let pantryItems = loadPantryItems()
    let pantryNames = pantryItems.map { normalizeIngredientName($0.name) }

    let missingIngredients = recipe.ingredients.filter { ingredient in
        let normalizedIngredient = normalizeIngredientName(ingredient.name)

        let foundInPantry = pantryNames.contains { pantryName in
            pantryName == normalizedIngredient ||
            pantryName.contains(normalizedIngredient) ||
            normalizedIngredient.contains(pantryName)
        }

        return !foundInPantry
    }

    return missingIngredients.count
}

func missingIngredients(for recipe: Recipe) -> [String] {
    let pantryItems = loadPantryItems()
    let pantryNames = pantryItems.map { normalizeIngredientName($0.name) }

    return recipe.ingredients.compactMap { ingredient in
        let normalizedIngredient = normalizeIngredientName(ingredient.name)

        let foundInPantry = pantryNames.contains { pantryName in
            pantryName == normalizedIngredient ||
            pantryName.contains(normalizedIngredient) ||
            normalizedIngredient.contains(pantryName)
        }

        return foundInPantry ? nil : ingredient.name
    }
}

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    
                    // HEADER
                    HStack(spacing: 14) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 42))
                            .foregroundColor(.green)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("My Pantry")
                                .font(.largeTitle)
                                .fontWeight(.bold)

                            Text("Recipes, groceries, and meal planning in one place")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // RECIPES
                    HomeSection(title: "Recipes") {
                        NavigationLink(destination: RecipesView(initialCategory: "All")) {
                            FeatureCard(
                                title: "Recipes",
                                subtitle: "Browse and manage your saved meals",
                                icon: "book"
                            )
                        }
                    }

                    // SHOPPING
                    HomeSection(title: "Shopping") {
                        NavigationLink(destination: ShoppingListView()) {
                            FeatureCard(
                                title: "Shopping List",
                                subtitle: "Keep track of groceries you need",
                                icon: "cart"
                            )
                        }
                    }

                    // PLANNING
                    HomeSection(title: "Planning") {
                        NavigationLink(destination: MealPlannerView()) {
                            FeatureCard(
                                title: "Meal Planner",
                                subtitle: "Plan your meals for the week",
                                icon: "calendar"
                            )
                        }
                    }

                    // PANTRY
                    HomeSection(title: "Pantry") {
                        NavigationLink(destination: PantryView()) {
                            FeatureCard(
                                title: "Pantry Items",
                                subtitle: "Track what you already have at home",
                                icon: "cabinet"
                            )
                        }
                    }
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
        }
    }
}

struct HomeSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal)

            content
                .padding(.horizontal)
        }
    }
}

struct FeatureCard: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .frame(width: 50, height: 50)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct ShoppingListView: View {
    @State private var shoppingItems: [ShoppingItem] = []
    @State private var newItemName = ""
    @State private var newQuantity = ""
    @State private var selectedCategory = "Produce"
    @State private var showingClearCheckedAlert = false
    @State private var showingClearAllAlert = false
    @State private var showingDuplicateAlert = false
    @State private var pendingDuplicateItem: ShoppingItem?
    @State private var itemToEdit: ShoppingItem?

    var groupedItems: [(category: String, items: [ShoppingItem])] {
        shoppingCategories.compactMap { category in
            let itemsInCategory = shoppingItems.filter { $0.category == category }
            return itemsInCategory.isEmpty ? nil : (category, itemsInCategory)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Form {
                Section("Add Item") {
                    TextField("Item name", text: $newItemName)
                    TextField("Quantity (optional)", text: $newQuantity)

                    Picker("Category", selection: $selectedCategory) {
                        ForEach(shoppingCategories, id: \.self) { category in
                            Text(category)
                        }
                    }

                    Button("Add to Shopping List") {
                        addItem()
                    }
                    .disabled(newItemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .frame(height: 250)

            List {
                ForEach(groupedItems, id: \.category) { group in
                    Section(group.category) {
                        ForEach(group.items) { item in
                            NavigationLink(destination: EditShoppingItemView(item: binding(for: item))) {
                                HStack {
                                    Button {
                                        toggleItem(item)
                                    } label: {
                                        Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(item.isChecked ? .green : .secondary)
                                    }
                                    .buttonStyle(.plain)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.name)
                                            .strikethrough(item.isChecked)
                                            .foregroundColor(item.isChecked ? .secondary : .primary)

                                        if !item.quantity.isEmpty {
                                            Text(item.quantity)
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                        }
                                    }

                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { offsets in
                            deleteGroupedItems(offsets: offsets, items: group.items)
                        }
                    }
                }
            }
        }
        .navigationTitle("Shopping List")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Menu {
                    Button("Move Checked to Pantry") {
                        moveCheckedItemsToPantry()
                    }

                    Divider()

                    Button("Clear Checked", role: .destructive) {
                        showingClearCheckedAlert = true
                    }

                    Button("Clear All", role: .destructive) {
                        showingClearAllAlert = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .onAppear {
            shoppingItems = loadShoppingItems()
        }
        .onChange(of: shoppingItems) {
            saveShoppingItems(shoppingItems)
        }
        .alert("Clear checked items?", isPresented: $showingClearCheckedAlert) {
            Button("Cancel", role: .cancel) { }

            Button("Clear Checked", role: .destructive) {
                clearCheckedItems()
            }
        } message: {
            Text("This will remove all checked-off items from your shopping list.")
        }

        .alert("Clear entire shopping list?", isPresented: $showingClearAllAlert) {
            Button("Cancel", role: .cancel) { }

            Button("Clear All", role: .destructive) {
                clearAllItems()
            }
        } message: {
            Text("This will permanently remove every item from your shopping list.")
        }
        .alert("Item already exists", isPresented: $showingDuplicateAlert) {
            Button("Cancel", role: .cancel) { }

            Button("Update Existing") {
                itemToEdit = pendingDuplicateItem
                pendingDuplicateItem = nil
            }
        } message: {
            Text("This item is already on your shopping list. Would you like to update the existing item instead?")
        }
        .sheet(item: $itemToEdit) { item in
            ShoppingItemEditWrapper(item: item, shoppingItems: $shoppingItems)
        }
    }

    func addItem() {
        let trimmedName = newItemName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedQuantity = newQuantity.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else { return }

        let normalizedNewName = normalizeIngredientName(trimmedName)

        if let existingItem = shoppingItems.first(where: {
            normalizeIngredientName($0.name) == normalizedNewName
        }) {
            pendingDuplicateItem = existingItem
            showingDuplicateAlert = true
            return
        }

        shoppingItems.append(
            ShoppingItem(
                name: trimmedName,
                quantity: trimmedQuantity,
                category: selectedCategory
            )
        )

        newItemName = ""
        newQuantity = ""
        selectedCategory = "Produce"
        saveShoppingItems(shoppingItems)
    }

    func toggleItem(_ item: ShoppingItem) {
        if let index = shoppingItems.firstIndex(of: item) {
            shoppingItems[index].isChecked.toggle()
            saveShoppingItems(shoppingItems)
        }
    }
    func binding(for item: ShoppingItem) -> Binding<ShoppingItem> {
        guard let index = shoppingItems.firstIndex(where: { $0.id == item.id }) else {
            fatalError("Shopping item not found")
        }
        return $shoppingItems[index]
    }

    func deleteGroupedItems(offsets: IndexSet, items groupItems: [ShoppingItem]) {
        for offset in offsets {
            let itemToDelete = groupItems[offset]
            if let index = shoppingItems.firstIndex(of: itemToDelete) {
                shoppingItems.remove(at: index)
            }
        }
        saveShoppingItems(shoppingItems)
    }
    func clearCheckedItems() {
        shoppingItems.removeAll { $0.isChecked }
        saveShoppingItems(shoppingItems)
    }

    func clearAllItems() {
        shoppingItems.removeAll()
        saveShoppingItems(shoppingItems)
    }
    
    func moveCheckedItemsToPantry() {
        var currentPantryItems = loadPantryItems()

        var existingPantryNames = Set(
            currentPantryItems.map {
                $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            }
        )

        let checkedItems = shoppingItems.filter { $0.isChecked }

        var newPantryItems: [PantryItem] = []

        for item in checkedItems {
            let cleanedName = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let normalizedName = cleanedName.lowercased()

            guard !existingPantryNames.contains(normalizedName) else { continue }

            newPantryItems.append(
                PantryItem(
                    name: cleanedName,
                    quantity: item.quantity,
                    category: item.category
                )
            )

            existingPantryNames.insert(normalizedName)
        }

        currentPantryItems.append(contentsOf: newPantryItems)
        savePantryItems(currentPantryItems)

        shoppingItems.removeAll { $0.isChecked }
        saveShoppingItems(shoppingItems)
    }
}

struct ShoppingItemEditWrapper: View {
    let item: ShoppingItem
    @Binding var shoppingItems: [ShoppingItem]

    var body: some View {
        if let index = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            EditShoppingItemView(item: $shoppingItems[index])
        } else {
            Text("Item not found")
        }
    }
}

struct EditShoppingItemView: View {
    @Binding var item: ShoppingItem
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var quantity = ""
    @State private var category = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Info") {
                    TextField("Item Name", text: $name)
                    TextField("Quantity", text: $quantity)

                    Picker("Category", selection: $category) {
                        ForEach(shoppingCategories, id: \.self) { category in
                            Text(category)
                        }
                    }
                }
            }
            .navigationTitle("Edit Shopping Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        item.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        item.quantity = quantity.trimmingCharacters(in: .whitespacesAndNewlines)
                        item.category = category
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = item.name
                quantity = item.quantity
                category = item.category
            }
        }
    }
}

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
            mealPlan = loadMealPlan()
            recipes = loadSavedRecipes().sorted { $0.name < $1.name }
        }
        .onChange(of: mealPlan) {
            saveMealPlan(mealPlan)
        }
    }
    
    func addWeekIngredientsToShoppingList() {
        var currentShoppingItems = loadShoppingItems()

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
        saveShoppingItems(currentShoppingItems)
    }
}

struct PantryView: View {
    @State private var pantryItems: [PantryItem] = []
    @State private var newItemName = ""
    @State private var newQuantity = ""
    @State private var selectedCategory = "Pantry"
    @State private var showingDuplicateAlert = false

    var groupedItems: [(category: String, items: [PantryItem])] {
        shoppingCategories.compactMap { category in
            let itemsInCategory = pantryItems.filter { $0.category == category }
            return itemsInCategory.isEmpty ? nil : (category, itemsInCategory)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Form {
                Section("Add Pantry Item") {
                    TextField("Item name", text: $newItemName)
                    TextField("Quantity (optional)", text: $newQuantity)

                    Picker("Category", selection: $selectedCategory) {
                        ForEach(shoppingCategories, id: \.self) { category in
                            Text(category)
                        }
                    }

                    Button("Add to Pantry") {
                        addItem()
                    }
                    .disabled(newItemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .frame(height: 250)

            List {
                ForEach(groupedItems, id: \.category) { group in
                    Section(group.category) {
                        ForEach(group.items) { item in
                            NavigationLink(destination: EditPantryItemView(item: binding(for: item))) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.name)
                                            .font(.headline)

                                        if !item.quantity.isEmpty {
                                            Text(item.quantity)
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                        }
                                    }

                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { offsets in
                            deleteGroupedItems(offsets: offsets, items: group.items)
                        }
                    }
                }
            }
        }
        .navigationTitle("My Pantry")
        .onAppear {
            pantryItems = loadPantryItems()
        }
        .onChange(of: pantryItems) {
            savePantryItems(pantryItems)
        }
        .alert("Item already exists", isPresented: $showingDuplicateAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("This item is already in your pantry.")
        }
    }

    func addItem() {
        let trimmedName = newItemName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedQuantity = newQuantity.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else { return }

        let normalizedNewName = normalizeIngredientName(trimmedName)

        let alreadyExists = pantryItems.contains { item in
            normalizeIngredientName(item.name) == normalizedNewName
        }

        guard !alreadyExists else {
            showingDuplicateAlert = true
            return
        }

        pantryItems.append(
            PantryItem(
                name: trimmedName,
                quantity: trimmedQuantity,
                category: selectedCategory
            )
        )

        newItemName = ""
        newQuantity = ""
        selectedCategory = "Pantry"
        savePantryItems(pantryItems)
    }

    func deleteGroupedItems(offsets: IndexSet, items groupItems: [PantryItem]) {
        for offset in offsets {
            let itemToDelete = groupItems[offset]
            if let index = pantryItems.firstIndex(of: itemToDelete) {
                pantryItems.remove(at: index)
            }
        }
        savePantryItems(pantryItems)
    }
    func binding(for item: PantryItem) -> Binding<PantryItem> {
        guard let index = pantryItems.firstIndex(where: { $0.id == item.id }) else {
            fatalError("Pantry item not found")
        }
        return $pantryItems[index]
    }
}

struct EditPantryItemView: View {
    @Binding var item: PantryItem
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var quantity = ""
    @State private var category = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Info") {
                    TextField("Item Name", text: $name)
                    TextField("Quantity", text: $quantity)

                    Picker("Category", selection: $category) {
                        ForEach(shoppingCategories, id: \.self) { category in
                            Text(category)
                        }
                    }
                }
            }
            .navigationTitle("Edit Pantry Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        item.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        item.quantity = quantity.trimmingCharacters(in: .whitespacesAndNewlines)
                        item.category = category
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = item.name
                quantity = item.quantity
                category = item.category
            }
        }
    }
}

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
            saveRecipes()
        }
    }
    func deleteRecipe(at offsets: IndexSet) {
        recipes.remove(atOffsets: offsets)
        saveRecipes()
    }
    func deleteGroupedRecipes(offsets: IndexSet, recipes groupRecipes: [Recipe]) {
        for offset in offsets {
            let recipeToDelete = groupRecipes[offset]
            if let index = recipes.firstIndex(of: recipeToDelete) {
                recipes.remove(at: index)
            }
        }
        saveRecipes()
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
    func saveRecipes() {
        if let encoded = try? JSONEncoder().encode(recipes) {
            UserDefaults.standard.set(encoded, forKey: "savedRecipes")
        }
    }

    func loadRecipes() {
        if let savedData = UserDefaults.standard.data(forKey: "savedRecipes"),
           let decoded = try? JSONDecoder().decode([Recipe].self, from: savedData) {
            recipes = decoded
        } else {
            loadStarterRecipes()
        }
    }
}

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
        let pantryItems = loadPantryItems()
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
        var currentShoppingItems = loadShoppingItems()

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
        saveShoppingItems(currentShoppingItems)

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
                            .map { RecipeIngredient(name: String($0)) }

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

#Preview {
    ContentView()
}
