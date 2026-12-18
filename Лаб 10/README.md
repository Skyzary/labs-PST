# Лабораторна робота 10: Система обробки подій EventBus

Реалізація шини подій `EventBus` на Ruby з використанням `Block`, `Proc`, `Lambda` та замикань без сторонніх бібліотек і глобальних змінних.

## 📋 Реалізовані можливості

- Клас `EventSystem::EventBus`: `subscribe(event, &block)`, `unsubscribe(id)`, `publish(event, data)`, `use(&middleware)`.
- Фільтрація подій через `filter(event, condition)` (`Lambda`).
- Послідовний ланцюжок middleware (`Proc`): логування, валідація, збагачення даних, вимірювання часу виконання.
- Ізоляція помилок: збій одного обробника логується і не зупиняє інші.
- Обмежувач частоти публікацій на замиканні: `EventSystem.create_rate_limiter(limit)`.
- Статистика `stats` через `Enumerable` (опубліковані події, відхилені події, успішні виклики, помилки).

## 📁 Структура

```text
Лаб 10/
├── event_bus.rb   # EventSystem.create_rate_limiter та клас EventBus
├── main.rb        # Демонстрація підписок, фільтрів, middleware, помилок і rate limit
└── README.md      # Документація
```

## 🚀 Запуск

```bash
cd "Лаб 10"
ruby main.rb
```
