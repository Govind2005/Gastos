# Gastos 💸

**Gastos** is a sleek, modern, and privacy-focused personal budget management application built with Flutter. It helps you take control of your finances by tracking expenses, setting budgets, and visualizing your spending habits—all while keeping your data securely on your device.

---

## ✨ Features

- **📊 Dynamic Dashboard**: Get a bird's-eye view of your total balance, monthly income, and expenses with interactive charts.
- **📝 Transaction Tracking**: Quickly record your daily expenses and income with detailed information including categories, dates, and notes.
- **🎯 Budget Management**: Set realistic monthly budgets for various categories and receive real-time updates on your remaining balance.
- **🏷️ Custom Categories**: Organize your financial life with customizable categories, each with its own unique icon and color.
- **🔒 Local-First Storage**: Powered by **Hive**, your financial data never leaves your device, ensuring maximum privacy and offline availability.
- **📱 Responsive UI**: A beautiful, dark-themed interface built with **Manrope** typography for a premium look and feel.

---

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (Mobile, Android, iOS)
- **Database**: [Hive](https://docs.hivedb.dev/) (Fast, lightweight local NoSQL database)
- **State Management**: Reactive UI with Flutter's built-in tools.
- **Typography**: [Manrope Font Family](https://fonts.google.com/specimen/Manrope)

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.0.0 or higher)
- [Dart SDK](https://dart.dev/get-dart)
- An IDE with Flutter support (VS Code, Android Studio, etc.)

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/gastos_app.git
   cd gastos_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate Hive Adapters** (if needed):
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application**:
   ```bash
   flutter run
   ```

---

## 📖 How to Use

1. **Onboarding**: Complete the initial setup to personalize your experience.
2. **Dashboard**: Swipe through your financial summary and view spending trends.
3. **Adding Transactions**: Tap the **+** button to add a new expense or income. Select a category and enter the amount.
4. **Setting Budgets**: Navigate to the **Budgets** tab to set limits for specific categories like Food, Travel, or Entertainment.
5. **Manage Categories**: Head to **Settings** or the categories screen to add or modify icons and labels for your transactions.

---

## 📂 Project Structure

- `lib/models`: Data models for Transactions, Budgets, and Categories (using Hive adapters).
- `lib/screens`: All UI screens including Dashboard, Budgeting, and Settings.
- `lib/theme`: App-wide styling and dark-mode configurations.
- `lib/widgets`: Reusable UI components used across the app.
- `lib/utils`: Formatting and helper utilities.

---

