class ExpenseItem < ApplicationRecord
  belongs_to :expense, inverse_of: :expense_items
  has_many :expense_item_shares, dependent: :destroy, autosave: true, inverse_of: :expense_item
  has_many :users, through: :expense_item_shares

  validates :description, presence: true
  validates :amount_cents, numericality: { greater_than: 0 }
  validate :must_have_shares

  private

  def must_have_shares
    errors.add(:base, "each item needs at least one participant") if expense_item_shares.empty?
  end
end
