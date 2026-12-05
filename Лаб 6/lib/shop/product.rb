# frozen_string_literal: true

require_relative '../money_format'

module Shop
  # Окремий клас Product у просторі імен Shop (демонстрація: Inventory::Product != Shop::Product).
  class Product
    include MoneyFormat

    attr_reader :name, :retail_price_in_kopecks

    def initialize(name:, retail_price_in_kopecks:)
      @name = name
      @retail_price_in_kopecks = retail_price_in_kopecks
    end

    def label
      "#{@name} — #{format_money(@retail_price_in_kopecks)} (вітрина магазину)"
    end
  end
end
