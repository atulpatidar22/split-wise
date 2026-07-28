class ExpenseParticipant < ApplicationRecord
  belongs_to :expense, inverse_of: :expense_participants
  belongs_to :user

  validates :items_cents, :tax_cents, :tip_cents, :total_cents,
            numericality: { greater_than_or_equal_to: 0 }
  validates :user_id, uniqueness: { scope: :expense_id }
end
