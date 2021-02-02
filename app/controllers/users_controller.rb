class UsersController < ApplicationController
  before_action :set_user, only: [:show]

  def show; end

  private

  def set_user
    @user = current_user
    address
  end

  def address
    @address = @user.address || Address.new
  end
end
