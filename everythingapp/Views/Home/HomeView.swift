import SwiftUI

struct HomeView: View {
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

#Preview {
    HomeView()
}
