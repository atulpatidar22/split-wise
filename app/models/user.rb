class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :paid_expenses, class_name: "Expense", foreign_key: :payer_id, dependent: :destroy, inverse_of: :payer
  has_many :expense_participants, dependent: :destroy
  has_many :participated_expenses, through: :expense_participants, source: :expense
  has_many :expense_item_shares, dependent: :destroy
  has_many :sent_settlements, class_name: "Settlement", foreign_key: :payer_id, dependent: :destroy, inverse_of: :payer
  has_many :received_settlements, class_name: "Settlement", foreign_key: :payee_id, dependent: :destroy, inverse_of: :payee

  def friends
    User.where.not(id: id).order(:name)
  end

  def display_name
    name.presence || email
  end

  # Positive => other owes self; negative => self owes other.
  # Paying a friend reduces what you owe them (settlements_paid_to increases net).
  def net_balance_with(other)
    other_id = other.is_a?(User) ? other.id : other.to_i
    BalanceSheet.net_between(id, other_id)
  end

  def balances_by_friend
    nets = BalanceSheet.nets_for(id)
    friends.filter_map do |friend|
      net = nets[friend.id].to_i
      next if net.zero?

      { friend: friend, net_cents: net }
    end
  end

  def friends_you_owe
    balances_by_friend.select { |row| row[:net_cents].negative? }
                      .map { |row| row.merge(amount_cents: row[:net_cents].abs) }
  end

  def friends_who_owe_you
    balances_by_friend.select { |row| row[:net_cents].positive? }
                      .map { |row| row.merge(amount_cents: row[:net_cents]) }
  end

  def total_owing_cents
    friends_you_owe.sum { |row| row[:amount_cents] }
  end

  def total_owed_cents
    friends_who_owe_you.sum { |row| row[:amount_cents] }
  end

  def total_balance_cents
    total_owed_cents - total_owing_cents
  end

  def expenses_involving
    Expense
      .left_outer_joins(:expense_participants)
      .where("expenses.payer_id = :id OR expense_participants.user_id = :id", id: id)
      .distinct
      .includes(:payer, :expense_participants, :expense_items)
      .order(created_at: :desc)
  end
end
