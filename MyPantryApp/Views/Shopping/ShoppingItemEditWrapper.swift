import SwiftUI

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
