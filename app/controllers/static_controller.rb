class StaticController < ApplicationController
  include FriendsLoader

  def dashboard
    @you_owe = current_user.friends_you_owe
    @you_are_owed = current_user.friends_who_owe_you
    @total_owing_cents = current_user.total_owing_cents
    @total_owed_cents = current_user.total_owed_cents
    @total_balance_cents = current_user.total_balance_cents
    @participants = expense_participants
  end

  def person
    @person = User.find(params[:id])
    @expenses = @person.expenses_involving
    @participants = expense_participants
  end

  private

  def expense_participants
    [current_user] + @friends.to_a
  end
end
