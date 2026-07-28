# Aggregates pairwise net balances from expense shares and settlements.
# Positive net for user A vs B means B owes A.
class BalanceSheet
  def self.net_between(user_id, other_id)
    nets_for(user_id)[other_id.to_i].to_i
  end

  def self.nets_for(user_id)
    user_id = user_id.to_i
    nets = Hash.new(0)

    # Friends' shares on my paid expenses => they owe me
    ExpenseParticipant
      .joins(:expense)
      .where(expenses: { payer_id: user_id })
      .where.not(user_id: user_id)
      .group(:user_id)
      .sum(:total_cents)
      .each { |friend_id, cents| nets[friend_id] += cents }

    # My shares on friends' paid expenses => I owe them
    ExpenseParticipant
      .joins(:expense)
      .where(user_id: user_id)
      .where.not(expenses: { payer_id: user_id })
      .group("expenses.payer_id")
      .sum(:total_cents)
      .each { |friend_id, cents| nets[friend_id] -= cents }

    # I paid them => reduces what I owe (or they owe me less)
    Settlement.where(payer_id: user_id).group(:payee_id).sum(:amount_cents)
              .each { |friend_id, cents| nets[friend_id] += cents }

    # They paid me
    Settlement.where(payee_id: user_id).group(:payer_id).sum(:amount_cents)
              .each { |friend_id, cents| nets[friend_id] -= cents }

    nets
  end
end
