# frozen_string_literal: true

require 'json'
require_relative 'product'

module Inventory
  # Завантажує список товарів із JSON-файла, використовуючи шлях відносно __dir__.
  class Loader
    DEFAULT_DATA_PATH = File.expand_path('../../data/products.json', __dir__)

    def self.load(path = DEFAULT_DATA_PATH)
      raw = File.read(path, encoding: 'UTF-8')
      items = JSON.parse(raw)
      items.map { |item| Inventory::Product.from_hash(item) }
    end
  end
end
