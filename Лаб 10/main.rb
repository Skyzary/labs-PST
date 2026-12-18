# frozen_string_literal: true

require_relative 'event_bus'

limiter = EventSystem.create_rate_limiter(5)
bus = EventSystem::EventBus.new(rate_limiter: limiter)

# 1. Middleware (порядок виконання: логування -> валідація -> перетворення -> таймінг)
bus.use do |event, data, next_step|
  puts "[LOG] Подія :#{event} з даними #{data}"
  next_step.call(event, data)
end

bus.use do |event, data, next_step|
  if data.is_a?(Hash) && data[:invalid]
    puts "[VALIDATE] Подію :#{event} відхилено через невалідні дані"
    next false
  end
  next_step.call(event, data)
end

bus.use do |event, data, next_step|
  enriched = data.is_a?(Hash) ? data.merge(processed_at: Time.now.strftime('%H:%M:%S')) : data
  next_step.call(event, enriched)
end

bus.use do |event, data, next_step|
  started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  result = next_step.call(event, data)
  elapsed_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round(3)
  puts "[TIMER] :#{event} оброблено за #{elapsed_ms} ms"
  result
end

# 2. Фільтри (Lambda)
bus.filter(:order_created, ->(data) { data[:priority] == :high })
bus.filter(:user_login, ->(data) { data[:role] == :admin })

# 3. Підписки (Block)
sub1 = bus.subscribe(:order_created) do |data|
  puts "  -> Обробник #1: термінове замовлення ##{data[:id]} (#{data[:processed_at]})"
end

bus.subscribe(:order_created) do |_data|
  raise 'Тимчасовий збій сервісу сповіщень'
end

bus.subscribe(:order_created) do |data|
  puts "  -> Обробник #3: аудит замовлення ##{data[:id]} (виконався попри помилку #2)"
end

bus.subscribe(:user_login) do |data|
  puts "  -> Адмін увійшов: #{data[:user]}"
end

# 4. Публікації
puts '--- Публікація 1: пріоритетне замовлення ---'
bus.publish(:order_created, { id: 101, priority: :high })

puts "\n--- Публікація 2: звичайне замовлення (відхилено фільтром) ---"
bus.publish(:order_created, { id: 102, priority: :low })

puts "\n--- Публікація 3: невалідна подія (відхилено middleware) ---"
bus.publish(:order_created, { id: 103, priority: :high, invalid: true })

puts "\n--- Публікація 4: вхід адміна ---"
bus.publish(:user_login, { user: 'Олена', role: :admin })

puts "\n--- Відписка обробника #1 і повторна публікація ---"
bus.unsubscribe(sub1)
bus.publish(:order_created, { id: 104, priority: :high })

puts "\n--- Публікація 6: перевищення rate limit (5) ---"
bus.publish(:user_login, { user: 'Іван', role: :admin })

puts "\n=== Логи помилок ==="
bus.error_logs.each { |log| puts "  #{log}" }

puts "\n=== Статистика EventBus ==="
puts bus.stats
