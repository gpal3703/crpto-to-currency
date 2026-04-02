class Price < ApplicationRecord
  validates :symbol, presence: true, uniqueness: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_save :normalize_symbol

  private

  def normalize_symbol
    self.symbol = symbol.upcase
  end
end
