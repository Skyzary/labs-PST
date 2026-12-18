# frozen_string_literal: true

require_relative 'validator'

validator = UserValidation::Validator.new do |v|
  v.add_rule(:name, UserValidation::Rules.name_rule)
  v.add_rule(:age, UserValidation::Rules.age_rule)
  v.add_rule(:email, UserValidation::Rules.email_rule)
  v.add_rule(:password, UserValidation::Rules.password_rule)

  # Приклад any_of: резервний контакт — або валідний email, або телефон від 10 символів
  phone_or_email = UserValidation::Rules.any_of(
    UserValidation::Rules.email_rule,
    UserValidation::Rules.create_length_validator(10, 15)
  )
  v.add_rule(:contact, phone_or_email)
end

valid_user = {
  name: 'Володимир',
  age: 21,
  email: 'volodymyr@example.com',
  password: 'Password123',
  contact: '+380501234567'
}.freeze

invalid_user = {
  name: 'А',
  age: 15,
  email: 'invalid-email',
  password: 'short',
  contact: '123'
}.freeze

puts '=== Валідний користувач ==='
errors_ok = validator.validate(valid_user)
puts errors_ok.empty? ? 'Помилок немає! Користувач валідний.' : errors_ok

puts "\n=== Невалідний користувач (перевірка всіх полів без зупинки) ==="
errors_bad = validator.validate(invalid_user)
errors_bad.each { |err| puts "  - #{err}" }
puts "Усього знайдено помилок: #{errors_bad.size}"
