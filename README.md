# 📱 MyPantry

![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift)
![Platform](https://img.shields.io/badge/platform-iOS-lightgrey?logo=apple)
![SwiftUI](https://img.shields.io/badge/SwiftUI-UI-blue)
![Status](https://img.shields.io/badge/status-in%20development-yellow)
![License](https://img.shields.io/badge/license-MIT-green)

MyPantry is a SwiftUI-based iOS app designed to help users manage recipes, track pantry items, plan meals, and maintain a smart shopping list — all in one place.

The goal is to make cooking decisions easier by connecting what you have, what you need, and what you want to cook.

---

## 🚀 Features

### 🍽 Recipes
- Create, edit, and delete recipes  
- Ingredients added line-by-line → automatically become a checklist  
- Method steps added line-by-line → displayed as a numbered list  
- Mark recipes as favourites  
- Categorise recipes (Breakfast, Dinner, etc.)  
- “Ready to make” indicator based on pantry contents  

---

### 🛒 Shopping List
- Add items with:
  - Name  
  - Quantity (optional)  
  - Category  
- Items grouped by category (e.g. Produce, Dairy)  
- Check off items as you shop  
- Edit items via detail view  
- Duplicate prevention:
  - Warns if item already exists  
  - Option to update instead  
- Move checked items directly to Pantry  

---

### 🧺 Pantry
- Track ingredients you already have  
- Add items with quantity and category  
- Edit and delete items  
- Duplicate prevention  
- Used for smart recipe matching  

---

### 📅 Meal Planner
- Assign recipes to days of the week  
- Automatically add required ingredients to shopping list  
- Prevents duplicate additions  

---

## 🧠 Smart Features

### Ingredient Matching
Ingredients are automatically checked if they exist in the pantry using normalised text comparison:

- Removes units (e.g. “g”, “ml”, “cups”)  
- Removes numbers  
- Handles plural/singular forms  

Enables:
- “Missing ingredients” count  
- “Ready to make” status  

---

### Smart Shopping List Integration
- Only missing ingredients are added  
- Prevents duplicate entries  
- Ignores items already in shopping list  

---

## 🏗 Tech Stack
- **Language:** Swift  
- **Framework:** SwiftUI  
- **Architecture:** View-driven (moving toward modular structure)  
- **Persistence:** UserDefaults (JSON encoding/decoding)  

---

## 📁 Project Structure

MyPantryApp/
│
├── Services/
| └── StorageService.swift
|
├── Assests/
├── Models/
│ ├── Recipe.swift
│ ├── RecipeIngredient.swift
│ ├── ShoppingItem.swift
│ ├── PantryItem.swift
│ └── MealPlanDay.swift
│
├── Views/
│ ├── Home/
│ | ├── HomeSection.swift
│ | ├── HomeView.swift
│ │ └── FeatureCard.swift
│ ├── Recipes/
│ | ├── EditRecipeIngredientView.swift
│ | ├── AddRecipeView.swift
│ | ├── EditRecipeView.swift
│ | ├── RecipeDetailView.swift
│ │ └── RecipesView.swift
│ ├── Shopping/
│ | ├── EditShoppingItemView.swift
│ | ├── ShoppingItemEditWrapper.swift
│ │ └── ShoppingListView.swift
│ ├── Pantry/
│ | ├── EditPantryItemView.swift
│ │ └── PantryView.swift
│ └── MealPlanner/
│ │ └── MealPlannerView.swift
|
├── Helper/
│ ├── IngredientMatching.swift
│ └── Constants.swift
│
├── Assets.xcassets
├── RootView.swift
└── MyPantryApp.swift

---

## 🎯 Current Focus (MVP Phase)

- Prioritise speed and usability  
- Avoid overengineering  
- Keep input fast and flexible  

### In Progress
- Improving ingredient structure:
  - Quantity field  
  - Optional category (main, sauce, side)  
- Enhancing pantry matching accuracy  
- Improving UI consistency across ingredient checklist  

---

## 💡 Design Decisions
- Fast ingredient input (paste-first, refine later)  
- Practical matching over perfection  
- Consistent UI patterns across:
  - Recipes  
  - Pantry  
  - Shopping list  

---

## 🔮 Future Improvements
- Advanced ingredient parsing (units, quantities)  
- Core Data migration  
- iCloud sync  
- Nutrition tracking  
- Recipe sharing/export  
- Smart meal suggestions  

---

## ⚙️ How to Run
1. Open project in Xcode  
2. Select simulator or device  
3. Press ▶ Run  

---

## 🧑‍💻 Author

**Chris Booth**  
Aspiring developer building real-world iOS apps while learning SwiftUI
