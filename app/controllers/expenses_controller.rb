class ExpensesController < ApplicationController
  include FriendsLoader

  def create
    Expense.create_with_splits!(
      payer: current_user,
      description: expense_params[:description],
      tax_percent: expense_params[:tax_percent].presence || 0,
      tip_percent: expense_params[:tip_percent].presence || 0,
      items_attrs: items_attrs
    )
    redirect_to root_path, notice: "Expense added"
  rescue ActiveRecord::RecordInvalid => e
    redirect_to root_path, alert: e.record.errors.full_messages.to_sentence.presence || "Could not save expense"
  end

  private

  def expense_params
    params.require(:expense).permit(
      :description,
      :tax_percent,
      :tip_percent,
      items: [:description, :amount, { participant_ids: [] }]
    )
  end

  def items_attrs
    raw = expense_params[:items]
    return [] if raw.blank?

    # Accept hash-of-hashes from form fields like expense[items][0][description]
    collection = raw.respond_to?(:values) && !raw.is_a?(Array) ? raw.values : Array(raw)
    collection.map do |item|
      item = item.to_unsafe_h if item.respond_to?(:to_unsafe_h)
      item.to_h.with_indifferent_access
    end.reject { |item| item[:description].blank? && item[:amount].blank? }
  end
end
