module AdminRedirectionSupport
  extend ActiveSupport::Concern

  included do
    before_action :clean_after_action_redirect
    # FIXME: probably rename the helper to match this file
    helper 'admin/dashboard_url_overrides'

    alias_method :original_redirect_to, :redirect_to
    alias_method :redirect_to, :dinamic_back_redirect_to
  end

  protected

  def dinamic_back_redirect_to(*args)
    if params[:after_action_redirect].present?
      original_redirect_to params[:after_action_redirect]
    else
      original_redirect_to(*args)
    end
  end

  # FIXME: security to change
  def clean_after_action_redirect
    params.delete :after_action_redirect if params[:after_action_redirect] == 'bad_things'
  end
end
