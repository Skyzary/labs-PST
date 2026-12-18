# Лабораторна робота 8: Система обробки замовлень інтернет-магазину

Реалізація функціональної обробки замовлень у Ruby з використанням `Block`, `Proc`, `Lambda` та `Enumerable` без сторонніх бібліотек і без мутації вихідних даних.

## 📋 Реалізовані можливості

- `filter_orders(orders, &block)` — фільтрування замовлень за блоком умови.
- `transform_orders(orders, transformer)` — перетворення замовлень через `Proc` (знижка, податок, регістр статусу).
- `group_orders(orders, &block)` — групування за статусом, категорією або клієнтом.
- `calculate_stats(orders)` — загальна сума, середня сума, мінімум, максимум і кількість через `Enumerable`.
- `create_status_filter(status)` та `create_amount_filter(min, max)` — генератори фільтрів, що повертають `Lambda`.

## 📁 Структура

```text
Лаб 8/
├── order_processor.rb   # Модуль OrderProcessor
├── main.rb              # Демонстрація всіх функцій і прикладів
└── README.md            # Документація
```

## 🚀 Запуск

```bash
cd "Лаб 8"
ruby main.rb
```
