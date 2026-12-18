# frozen_string_literal: true

module UserValidation
  module Rules
    module_function

    # Замикання: повертає Lambda для перевірки довжини рядка
    def create_length_validator(min, max)
      ->(value) do
        unless value.is_a?(String)
          return "має бути рядком"
        end

        len = value.strip.length
        return nil if len.between?(min, max)

        "довжина має бути від #{min} до #{max} символів (зараз #{len})"
      end
    end

    # Замикання: повертає Lambda для перевірки числа в інтервалі
    def create_range_validator(min, max)
      ->(value) do
        unless value.is_a?(Numeric)
          return "має бути числом"
        end

        return nil if value.between?(min, max)

        "значення має бути від #{min} до #{max} (зараз #{value})"
      end
    end

    # Комбінатор: усі правила мають бути виконані (повертає Lambda)
    def all_of(*rules)
      ->(value) do
        errors = rules.filter_map { |rule| rule.call(value) }
        errors.empty? ? nil : errors.join('; ')
      end
    end

    # Комбінатор: хоча б одне правило має бути виконане (повертає Lambda)
    def any_of(*rules)
      ->(value) do
        errors = rules.map { |rule| rule.call(value) }
        return nil if errors.any?(&:nil?)

        "не відповідає жодній з умов: #{errors.compact.join(' або ')}"
      end
    end

    # Готові Lambda-правила для користувача
    def name_rule
      create_length_validator(3, 30)
    end

    def age_rule
      create_range_validator(18, 100)
    end

    def email_rule
      has_at = ->(v) { v.is_a?(String) && v.include?('@') ? nil : "має містити '@'" }
      has_dot = ->(v) { v.is_a?(String) && v.include?('.') ? nil : "має містити крапку '.'" }
      all_of(has_at, has_dot)
    end

    def password_rule
      min_len = ->(v) { v.is_a?(String) && v.length >= 8 ? nil : 'має містити щонайменше 8 символів' }
      has_digit = ->(v) { v.is_a?(String) && /\d/.match?(v) ? nil : 'має містити хоча б одну цифру' }
      has_letter = ->(v) { v.is_a?(String) && /[a-zA-Zа-яА-ЯіїєґІЇЄҐ]/.match?(v) ? nil : 'має містити хоча б одну літеру' }
      all_of(min_len, has_digit, has_letter)
    end
  end

  class Validator
    DEFAULT_FORMATTER = proc { |field, message| "Поле '#{field}': #{message}" }

    def initialize(error_formatter: DEFAULT_FORMATTER)
      @rules = Hash.new { |h, k| h[k] = [] }
      @error_formatter = error_formatter
      yield self if block_given?
    end

    def add_rule(field, rule)
      raise ArgumentError, 'Правило має бути Lambda' unless rule.is_a?(Proc) && rule.lambda?

      @rules[field.to_sym] << rule
      self
    end

    # Перевіряє всі поля, не зупиняючись на першій помилці, і не змінює об'єкт user.
    def validate(user)
      errors = []

      @rules.each do |field, field_rules|
        value = extract_field(user, field)
        field_rules.each do |rule|
          message = rule.call(value)
          next if message.nil?

          formatted = @error_formatter.call(field, message)
          errors << formatted
          yield(field, formatted) if block_given?
        end
      end

      errors
    end

    private

    def extract_field(user, field)
      return user[field] if user.is_a?(Hash) && user.key?(field)
      return user[field.to_s] if user.is_a?(Hash) && user.key?(field.to_s)
      return user.public_send(field) if user.respond_to?(field)

      nil
    end
  end
end
