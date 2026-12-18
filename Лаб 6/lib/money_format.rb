# frozen_string_literal: true

# Модуль-міксин для форматування грошових сум із копійок у гривні.
# Підключається в класи через `include MoneyFormat`.
module MoneyFormat
  def format_money(kopecks)
    grn = kopecks / 100
    kop = kopecks % 100
    formatted_grn = grn.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1 ').reverse
    format('%s.%02d грн', formatted_grn, kop)
  end
end
