import SwiftUI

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
            shoppingItems = StorageService.loadShoppingItems()
        }
        .onChange(of: shoppingItems) {
            StorageService.saveShoppingItems(shoppingItems)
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

        let normalizedNewName = IngredientMatching.normalize(trimmedName)

        if let existingItem = shoppingItems.first(where: { item in
            IngredientMatching.normalize(item.name) == normalizedNewName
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
        StorageService.saveShoppingItems(shoppingItems)
    }

    func toggleItem(_ item: ShoppingItem) {
        if let index = shoppingItems.firstIndex(of: item) {
            shoppingItems[index].isChecked.toggle()
            StorageService.saveShoppingItems(shoppingItems)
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
        StorageService.saveShoppingItems(shoppingItems)
    }
    func clearCheckedItems() {
        shoppingItems.removeAll { $0.isChecked }
        StorageService.saveShoppingItems(shoppingItems)
    }

    func clearAllItems() {
        shoppingItems.removeAll()
        StorageService.saveShoppingItems(shoppingItems)
    }
    
    func moveCheckedItemsToPantry() {
        var currentPantryItems = StorageService.loadPantryItems()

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
        StorageService.savePantryItems(currentPantryItems)

        shoppingItems.removeAll { $0.isChecked }
        StorageService.saveShoppingItems(shoppingItems)
    }
}
