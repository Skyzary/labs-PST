# Лабораторна робота 9: Універсальна система валідації даних користувача

Система валідації даних користувача на Ruby з використанням `Block`, `Proc`, `Lambda` та замикань без сторонніх бібліотек.

## 📋 Реалізовані можливості

- Клас `UserValidation::Validator` з методами `add_rule(field, rule)` та `validate(user)`.
- Генератори правил на замиканнях: `create_length_validator(min, max)` та `create_range_validator(min, max)`.
- Комбінатори правил: `all_of(*rules)` та `any_of(*rules)`.
- Готові правила для `name`, `age`, `email`, `password`.
- Повна перевірка всіх полів без переривання на першій помилці й без мутації вхідних даних.

## 📁 Структура

```text
Лаб 9/
├── validator.rb   # Модуль UserValidation::Rules і клас Validator
├── main.rb        # Демонстрація валідації валідних і невалідних даних
└── README.md      # Документація
```

## 🚀 Запуск

```bash
cd "Лаб 9"
ruby main.rb
```
