import SwiftUI

struct EditRecipeStepView: View {
    @Binding var step: RecipeStep
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Step") {
                    TextField("Step text", text: $text, axis: .vertical)
                        .lineLimit(3...6)

                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Edit Step")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        step.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        step.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        dismiss()
                    }
                }
            }
            .onAppear {
                text = step.text
                notes = step.notes
            }
        }
    }
}
