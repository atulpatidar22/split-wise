class Expense < ApplicationRecord
  belongs_to :payer, class_name: "User"

  has_many :expense_items, dependent: :destroy, autosave: true, inverse_of: :expense
  has_many :expense_participants, dependent: :destroy, autosave: true, inverse_of: :expense
  has_many :participants, through: :expense_participants, source: :user

  validates :description, presence: true
  validates :tax_percent, :tip_percent,
            numericality: { greater_than_or_equal_to: 0 }
  validate :must_have_items
  validate :must_have_participants

  def self.create_with_splits!(payer:, description:, tax_percent:, tip_percent:, items_attrs:)
    transaction do
      expense = new(
        payer: payer,
        description: description,
        tax_percent: tax_percent.to_d,
        tip_percent: tip_percent.to_d
      )
      ExpenseSplitter.apply!(expense, items_attrs: items_attrs)
      expense.save!
      expense
    end
  end

  def subtotal_cents
    expense_items.sum(&:amount_cents)
  end

  def tax_cents
    percent_of(subtotal_cents, tax_percent)
  end

  def tip_cents
    percent_of(subtotal_cents, tip_percent)
  end

  def grand_total_cents
    subtotal_cents + tax_cents + tip_cents
  end

  def participant_share_for(user)
    expense_participants.find { |p| p.user_id == user.id }
  end

  private

  def percent_of(cents, percent)
    ((cents * percent.to_d) / 100).round
  end

  def must_have_items
    errors.add(:base, "must include at least one item") if expense_items.empty?
  end

  def must_have_participants
    errors.add(:base, "must include at least one participant") if expense_participants.empty?
  end
end
