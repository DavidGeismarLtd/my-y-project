class SitemapsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    render file: "public/sitemaps/#{current_tenant.full_domain}/sitemap.xml", layout: false
  end
end
