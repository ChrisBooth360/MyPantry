import SwiftUI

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
            pantryItems = StorageService.loadPantryItems()
        }
        .onChange(of: pantryItems) {
            StorageService.savePantryItems(pantryItems)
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

        let normalizedNewName = IngredientMatching.normalize(trimmedName)

        let alreadyExists = pantryItems.contains { item in
            IngredientMatching.normalize(item.name) == normalizedNewName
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
        StorageService.savePantryItems(pantryItems)
    }

    func deleteGroupedItems(offsets: IndexSet, items groupItems: [PantryItem]) {
        for offset in offsets {
            let itemToDelete = groupItems[offset]
            if let index = pantryItems.firstIndex(of: itemToDelete) {
                pantryItems.remove(at: index)
            }
        }
        StorageService.savePantryItems(pantryItems)
    }
    func binding(for item: PantryItem) -> Binding<PantryItem> {
        guard let index = pantryItems.firstIndex(where: { $0.id == item.id }) else {
            fatalError("Pantry item not found")
        }
        return $pantryItems[index]
    }
}
