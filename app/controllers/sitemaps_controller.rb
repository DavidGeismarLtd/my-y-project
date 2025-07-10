class SitemapsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    @account = current_tenant
    respond_to do |format|
      format.xml { redirect_to(@account.sitemap_url, allow_other_host: true) }
    end
  end
end
