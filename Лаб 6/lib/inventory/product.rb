# frozen_string_literal: true

require_relative '../money_format'

module Inventory
  # Модель товару на складі в просторі імен Inventory.
  class Product
    include MoneyFormat

    attr_reader :sku, :name, :category, :price_in_kopecks, :quantity

    def initialize(sku:, name:, category:, price_in_kopecks:, quantity:)
      @sku = sku
      @name = name
      @category = category
      @price_in_kopecks = price_in_kopecks
      @quantity = quantity
    end

    def self.from_hash(hash)
      new(
        sku: hash.fetch('sku'),
        name: hash.fetch('name'),
        category: hash.fetch('category'),
        price_in_kopecks: hash.fetch('price_in_kopecks'),
        quantity: hash.fetch('quantity')
      )
    end

    def total_value_in_kopecks
      @price_in_kopecks * @quantity
    end

    def formatted_price
      format_money(@price_in_kopecks)
    end

    def formatted_total
      format_money(total_value_in_kopecks)
    end
  end
end
