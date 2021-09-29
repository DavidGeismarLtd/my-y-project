class UsersController < ApplicationController
  def show; end

  def destroy
    user = User.find(params[:id])
    if user
      authorize(user)
      user.destroy
      flash[:success] = I18n.t('user.delete.success')
      redirect_to root_path
    end
  end
end
