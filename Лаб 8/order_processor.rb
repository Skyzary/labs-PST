# frozen_string_literal: true

module OrderProcessor
  module_function

  # 1. Фільтрування: отримує блок умови (або може бути викликаний з &lambda) і повертає новий масив.
  def filter_orders(orders, &predicate)
    raise ArgumentError, 'Потрібен блок умови для фільтрування' unless block_given?

    orders.select { |order| predicate.call(order) }.map(&:dup)
  end

  # 2. Перетворення: приймає Proc і повертає новий масив перетворених замовлень без зміни вихідних даних.
  def transform_orders(orders, transformer)
    raise ArgumentError, 'transformer має бути об’єктом Proc' unless transformer.is_a?(Proc)

    orders.map { |order| transformer.call(order.dup) }
  end

  # 3. Групування: групує замовлення за ключем, який повертає блок.
  def group_orders(orders, &key_selector)
    raise ArgumentError, 'Потрібен блок для групування' unless block_given?

    orders.group_by { |order| key_selector.call(order) }
          .transform_values { |group| group.map(&:dup) }
  end

  # 4. Статистика: загальна сума, середня сума, максимум, мінімум і кількість (через Enumerable).
  def calculate_stats(orders)
    return { count: 0, total: 0.0, average: 0.0, min: nil, max: nil } if orders.empty?

    amounts = orders.map { |order| order[:amount] }
    total = amounts.reduce(0.0, :+)
    min, max = amounts.minmax

    {
      count: orders.count,
      total: total.round(2),
      average: (total / orders.count).round(2),
      min: min,
      max: max
    }
  end

  # 5a. Генератор фільтра за статусом (повертає Lambda).
  def create_status_filter(status)
    target = status.to_s.downcase
    ->(order) { order[:status].to_s.downcase == target }
  end

  # 5b. Генератор фільтра за інтервалом суми (повертає Lambda).
  def create_amount_filter(min, max)
    raise ArgumentError, 'min не може бути більшим за max' if min > max

    ->(order) { order[:amount].between?(min, max) }
  end
end
