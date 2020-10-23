class AddressesController < ApplicationController
  def create
    if Address.create(address_params)
      redirect_back fallback_location: profile_path
    else
      flash[:error] = "Votre adresse n'a pas pu être sauvegardée"
      redirect_back fallback_location: profile_path
    end
  end

  private

  def address_params
    params.require(:address).permit([:user_id, :first_name, :last_name, :zipcode, :line_1, :line_2, :city])
  end
end
