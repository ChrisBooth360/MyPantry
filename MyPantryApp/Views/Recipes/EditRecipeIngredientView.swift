import SwiftUI

struct EditRecipeIngredientView: View {
    @Binding var ingredient: RecipeIngredient
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var quantity = ""
    @State private var category = ""
    @State private var notes = ""

    let categories = ["", "Main", "Seasoning", "Side", "Sauce", "Topping"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Ingredient") {
                    TextField("Name", text: $name)
                    TextField("Quantity", text: $quantity)

                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { cat in
                            Text(cat.isEmpty ? "None" : cat)
                                .tag(cat)
                        }
                    }

                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Edit Ingredient")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        ingredient.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        ingredient.quantity = quantity.trimmingCharacters(in: .whitespacesAndNewlines)
                        ingredient.category = category
                        ingredient.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = ingredient.name
                quantity = ingredient.quantity
                category = ingredient.category
                notes = ingredient.notes
            }
        }
    }
}
