# Лабораторна робота 6: Модулі, підключення файлів, Gems і Bundler

Консольний проєкт **«Облік товарів»** (`Inventory`), який демонструє роботу з модулями як просторами імен, міксинами (`include`), підключенням файлів (`require` / `require_relative`), безпечними шляхами до даних (`__dir__`) та керуванням залежностями через **Bundler** (`Gemfile` і `Gemfile.lock`).

## 📋 Що реалізовано

- **Модулі як простори імен (`lib/inventory.rb`, `lib/shop/product.rb`)**:
  - `Inventory::TITLE` — константа модуля.
  - `Inventory.description` — метод модуля (`def self.description`).
  - `Inventory::Product` і `Shop::Product` — два незалежні класи з однаковою назвою в різних просторах імен (`Inventory::Product != Shop::Product`).
- **Міксин (`lib/money_format.rb`)**:
  - Модуль `MoneyFormat` підключається в класи через `include MoneyFormat` для форматування суми з копійок у гривні.
- **Підключення файлів та структура проєкту**:
  - `require_relative` для власних файлів, `require` для бібліотек (`json`, `terminal-table`).
  - `lib/` містить код без побічних ефектів; `bin/report.rb` — точка запуску.
  - Шлях до `data/products.json` будується через `File.expand_path('../../data/products.json', __dir__)`, тому скрипт коректно працює з будь-якої поточної директорії.
- **Gems і Bundler (`Gemfile`, `Gemfile.lock`)**:
  - Залежності: `json` та `terminal-table` (`~> 3.0.2`).
  - Зафіксовані точні версії у `Gemfile.lock`.

## 📁 Структура

```text
Лаб 6/
├── Gemfile
├── Gemfile.lock
├── README.md
├── bin/
│   └── report.rb          # Точка запуску
├── data/
│   └── products.json      # Дані про товари
└── lib/
    ├── money_format.rb    # Міксин форматування грошей
    ├── inventory.rb       # Простір імен Inventory (без побічних ефектів)
    ├── inventory/
    │   ├── product.rb     # Inventory::Product
    │   ├── loader.rb      # Inventory::Loader (читання JSON через __dir__)
    │   └── report.rb      # Inventory::Report (таблиця terminal-table)
    └── shop/
        └── product.rb     # Shop::Product (окремий простір імен)
```

## 🚀 Встановлення залежностей та запуск

```bash
cd "Лаб 6"
bundle install
bundle exec ruby bin/report.rb
```
