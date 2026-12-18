# frozen_string_literal: true

require_relative 'order_processor'

orders = [
  { id: 1, customer: 'Олена', amount: 1500.0, status: 'paid', category: 'electronics' },
  { id: 2, customer: 'Іван', amount: 450.0, status: 'pending', category: 'books' },
  { id: 3, customer: 'Марія', amount: 2200.0, status: 'paid', category: 'clothing' },
  { id: 4, customer: 'Олена', amount: 900.0, status: 'cancelled', category: 'books' },
  { id: 5, customer: 'Петро', amount: 3100.0, status: 'paid', category: 'electronics' },
  { id: 6, customer: 'Іван', amount: 750.0, status: 'pending', category: 'clothing' }
].map(&:freeze).freeze

puts '=== 1. Фільтрування (Block) ==='
paid_orders = OrderProcessor.filter_orders(orders) { |o| o[:status] == 'paid' }
puts "Оплачені замовлення: #{paid_orders.map { |o| "##{o[:id]} (#{o[:customer]})" }.join(', ')}"

large_orders = OrderProcessor.filter_orders(orders) { |o| o[:amount] > 1000 }
puts "Сума > 1000: #{large_orders.map { |o| "##{o[:id]}: #{o[:amount]}" }.join(', ')}"

electronics = OrderProcessor.filter_orders(orders) { |o| o[:category] == 'electronics' }
puts "Категорія electronics: #{electronics.map { |o| "##{o[:id]} (#{o[:customer]})" }.join(', ')}"

puts "\n=== 2. Перетворення (Proc) ==="
discount_10 = proc { |o| o.merge(amount: (o[:amount] * 0.9).round(2)) }
tax_20 = proc { |o| o.merge(amount: (o[:amount] * 1.2).round(2)) }
uppercase_status = proc { |o| o.merge(status: o[:status].upcase) }

puts "Знижка 10% (перші 2): #{OrderProcessor.transform_orders(orders.first(2), discount_10)}"
puts "Податок 20% (перші 2): #{OrderProcessor.transform_orders(orders.first(2), tax_20)}"
puts "Статус у верхньому регістрі (перші 2): #{OrderProcessor.transform_orders(orders.first(2), uppercase_status)}"

puts "\n=== 3. Групування (&block) ==="
by_status = OrderProcessor.group_orders(orders) { |o| o[:status] }
puts "За статусом: #{by_status.transform_values(&:size)}"

by_category = OrderProcessor.group_orders(orders) { |o| o[:category] }
puts "За категорією: #{by_category.transform_values(&:size)}"

by_customer = OrderProcessor.group_orders(orders) { |o| o[:customer] }
puts "За клієнтом: #{by_customer.transform_values(&:size)}"

puts "\n=== 4. Статистика (Enumerable) ==="
puts "Усі замовлення: #{OrderProcessor.calculate_stats(orders)}"
puts "Тільки оплачені: #{OrderProcessor.calculate_stats(paid_orders)}"

puts "\n=== 5. Генератори фільтрів (Lambda) ==="
pending_filter = OrderProcessor.create_status_filter('pending')
mid_amount_filter = OrderProcessor.create_amount_filter(500, 2000)

puts "Очікують оплати: #{OrderProcessor.filter_orders(orders, &pending_filter).map { |o| o[:id] }}"
puts "Сума 500..2000: #{OrderProcessor.filter_orders(orders, &mid_amount_filter).map { |o| o[:id] }}"
