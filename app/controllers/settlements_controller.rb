class SettlementsController < ApplicationController
  include FriendsLoader

  def create
    payee = User.find(settlement_params[:payee_id])
    amount_cents = money_to_cents(settlement_params[:amount])

    Settlement.record!(
      payer: current_user,
      payee: payee,
      amount_cents: amount_cents,
      notes: settlement_params[:notes]
    )
    redirect_to root_path, notice: "Settlement recorded"
  rescue ActiveRecord::RecordInvalid => e
    redirect_to root_path, alert: e.record.errors.full_messages.to_sentence.presence || "Could not record settlement"
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Friend not found"
  end

  private

  def settlement_params
    params.require(:settlement).permit(:payee_id, :amount, :notes)
  end

  def money_to_cents(value)
    return 0 if value.blank?

    (BigDecimal(value.to_s) * 100).round
  end
end
