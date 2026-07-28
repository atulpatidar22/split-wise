class ExpenseItemShare < ApplicationRecord
  belongs_to :expense_item, inverse_of: :expense_item_shares
  belongs_to :user

  validates :amount_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :user_id, uniqueness: { scope: :expense_item_id }
end
