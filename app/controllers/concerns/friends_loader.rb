module FriendsLoader
  extend ActiveSupport::Concern

  included do
    before_action :load_friends, if: :user_signed_in?
  end

  private

  def load_friends
    @friends = current_user.friends
  end
end
