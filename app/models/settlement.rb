class Settlement < ApplicationRecord
  belongs_to :payer, class_name: "User"
  belongs_to :payee, class_name: "User"

  validates :amount_cents, numericality: { greater_than: 0 }
  validate :payer_and_payee_must_differ

  def self.record!(payer:, payee:, amount_cents:, notes: nil)
    create!(
      payer: payer,
      payee: payee,
      amount_cents: amount_cents,
      notes: notes
    )
  end

  private

  def payer_and_payee_must_differ
    return if payer_id.blank? || payee_id.blank?
    return if payer_id != payee_id

    errors.add(:payee_id, "cannot be the same as payer")
  end
end
