class UsersController < ApplicationController
  def show; end

  def destroy
    user = User.find(params[:id])
    if user
      user.destroy
      flash[:success] = 'Votre compte a bien été supprimé. Nous sommes désolé de vous voir partir'
      redirect_to root_path
    end
  end
end
