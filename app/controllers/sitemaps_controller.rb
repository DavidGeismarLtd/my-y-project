class SitemapsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    # https://support.cloudinary.com/hc/en-us/community/posts/360009892160-is-it-possible-to-store-XML-files-on-Cloudinary-
    # sitemap_link stored on account_table
    respond_to do |format|
      # get file from cloudinary
      format.xml { render file: "public/sitemaps/#{current_tenant.full_domain}/sitemap.xml", layout: false }
    end
  end
end

# robotscontroller -> robots.txt
