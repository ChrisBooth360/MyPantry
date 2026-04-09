import SwiftUI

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
