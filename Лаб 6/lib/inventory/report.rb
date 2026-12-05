# frozen_string_literal: true

require 'terminal-table'
require_relative '../money_format'

module Inventory
  # Формує консольний звіт про товари за допомогою гема terminal-table.
  class Report
    include MoneyFormat

    def initialize(products)
      @products = products
    end

    def total_quantity
      @products.sum(&:quantity)
    end

    def total_value_in_kopecks
      @products.sum(&:total_value_in_kopecks)
    end

    def to_table
      rows = @products.map do |p|
        [p.sku, p.name, p.category, p.formatted_price, p.quantity, p.formatted_total]
      end

      rows << :separator
      rows << ['', 'РАЗОМ', '', '', total_quantity, format_money(total_value_in_kopecks)]

      Terminal::Table.new(
        title: "#{Inventory::TITLE} — #{Inventory.description}",
        headings: %w[Артикул Назва Категорія Ціна К-сть Вартість],
        rows: rows
      ) do |t|
        t.align_column(3, :right)
        t.align_column(4, :right)
        t.align_column(5, :right)
      end
    end
  end
end
