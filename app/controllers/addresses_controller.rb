class AddressesController < ApplicationController
  def create
    flash[:error] = "Votre adresse n'a pas pu être sauvegardée" unless Address.create(address_params)
    redirect_back fallback_location: profile_path
  end

  private

  def address_params
    params.require(:address).permit([:user_id, :first_name, :last_name, :zipcode, :line_1, :line_2, :city])
  end
end
