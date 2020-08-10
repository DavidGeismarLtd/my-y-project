class StaticPagesController < ApplicationController

  def about; end

  private

  def contact_form_params
    params.permit(
      :first_name,
      :last_name,
      :email,
      :message
    )
  end
end
