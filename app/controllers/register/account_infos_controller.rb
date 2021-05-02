module Register
  class AccountInfosController < ApplicationController
    layout 'platform'
    skip_before_action :authenticate_user!
    skip_before_action :set_global_editables

    def new
      # An instance of AccountInfo is created just the
      # same as you would for any Active Record object.
      if params[:stripe] == 'fail'
        flash[:error] = "Une erreur s'est produite et votre compte stripe ne peut être créér. Merci de nous contacter pour régler le problème"
      end
      @account_info = if session[:account_infos]
                        AccountInfo.new(
                          name: session[:account_infos]['name'],
                          email: session[:account_infos]['email'],
                          subdomain: session[:account_infos]['subdomain']
                        )
                      else
                        AccountInfo.new
                      end
    end

    def create
      # Again, an instance of AccountInfo is created
      # just the same as you would for any Active
      # Record object.

      @account_info = AccountInfo.new(account_info_params)

      # The valid? method is also called just the same
      # as for any Active Record object.
      if @account_info.valid?

        # Instead of persisting the values to the
        # database, we're temporarily storing the
        # values in the session.
        session[:account_infos] = {
          'name' => @account_info.name,
          'email' => @account_info.email,
          'subdomain' => @account_info.subdomain.downcase
        }

        redirect_to new_register_account_plan_path
      else
        render :new
      end
    end

    private

    # The strong params work exactly as they would
    # for an Active Record object.
    def account_info_params
      params.require(:register_account_info).permit(
        :email,
        :subdomain,
        :name
      )
    end
  end
end
