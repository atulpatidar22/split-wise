# Splits itemized bill amounts across participants and builds AR associations in memory.
# Called from Expense.create_with_splits! — keeps controllers skinny.
class ExpenseSplitter
  def self.apply!(expense, items_attrs:)
    new(expense, items_attrs).apply!
  end

  def initialize(expense, items_attrs)
    @expense = expense
    @items_attrs = Array(items_attrs)
  end

  def apply!
    raise ActiveRecord::RecordInvalid, expense_with_error("must include at least one item") if @items_attrs.empty?

    participant_ids = collect_participant_ids
    raise ActiveRecord::RecordInvalid, expense_with_error("must include at least one participant") if participant_ids.empty?

    items_totals = Hash.new(0)

    @items_attrs.each do |raw|
      attrs = raw.to_h.with_indifferent_access
      amount_cents = money_to_cents(attrs[:amount])
      share_user_ids = Array(attrs[:participant_ids]).map(&:to_i).uniq.sort
      description = attrs[:description].to_s.strip

      item = @expense.expense_items.build(
        description: description.presence || "Item",
        amount_cents: amount_cents
      )

      if share_user_ids.empty?
        item.errors.add(:base, "each item needs at least one participant")
        @expense.errors.add(:base, "each item needs at least one participant")
        raise ActiveRecord::RecordInvalid, @expense
      end

      if amount_cents <= 0
        @expense.errors.add(:base, "item amounts must be greater than zero")
        raise ActiveRecord::RecordInvalid, @expense
      end

      split_cents(amount_cents, share_user_ids).each do |user_id, share_cents|
        item.expense_item_shares.build(user_id: user_id, amount_cents: share_cents)
        items_totals[user_id] += share_cents
      end
    end

    subtotal = items_totals.values.sum
    tax_total = percent_of(subtotal, @expense.tax_percent)
    tip_total = percent_of(subtotal, @expense.tip_percent)

    tax_shares = split_cents(tax_total, participant_ids)
    tip_shares = split_cents(tip_total, participant_ids)

    participant_ids.each do |user_id|
      items = items_totals[user_id]
      tax = tax_shares[user_id]
      tip = tip_shares[user_id]
      @expense.expense_participants.build(
        user_id: user_id,
        items_cents: items,
        tax_cents: tax,
        tip_cents: tip,
        total_cents: items + tax + tip
      )
    end

    @expense
  end

  private

  def collect_participant_ids
    @items_attrs.flat_map do |raw|
      Array(raw.to_h.with_indifferent_access[:participant_ids]).map(&:to_i)
    end.uniq.sort
  end

  def money_to_cents(value)
    return 0 if value.blank?

    (BigDecimal(value.to_s) * 100).round
  end

  def percent_of(cents, percent)
    ((cents * percent.to_d) / 100).round
  end

  # Divides cents equally; remainder goes to the earliest user ids (stable).
  def split_cents(total_cents, user_ids)
    ids = user_ids.map(&:to_i).uniq.sort
    return {} if ids.empty?

    base = total_cents / ids.size
    remainder = total_cents % ids.size

    ids.each_with_index.with_object({}) do |(user_id, index), hash|
      hash[user_id] = base + (index < remainder ? 1 : 0)
    end
  end

  def expense_with_error(message)
    @expense.errors.add(:base, message)
    @expense
  end
end
