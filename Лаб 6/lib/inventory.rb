# frozen_string_literal: true

# Головний модуль простору імен Inventory.
# Код у lib/ не має побічних ефектів (нічого не виводить і не запускає під час require).
module Inventory
  TITLE = 'Облік товарів'

  def self.description
    'Звіт про товари на складі'
  end
end

require_relative 'money_format'
require_relative 'inventory/product'
require_relative 'inventory/loader'
require_relative 'inventory/report'
require_relative 'shop/product'
