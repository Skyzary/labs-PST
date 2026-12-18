#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/inventory'

data_path = ARGV[0] || Inventory::Loader::DEFAULT_DATA_PATH
products = Inventory::Loader.load(data_path)
report = Inventory::Report.new(products)

puts report.to_table

# Демонстрація просторів імен: Inventory::Product і Shop::Product — різні класи.
shop_item = Shop::Product.new(
  name: products.first.name,
  retail_price_in_kopecks: products.first.price_in_kopecks
)

puts
puts "Перевірка просторів імен:"
puts "  Inventory::Product == Shop::Product => #{Inventory::Product == Shop::Product}"
puts "  Приклад Shop::Product: #{shop_item.label}"
