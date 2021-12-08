# frozen_string_literal: true

# TODO: add logs
namespace :sitemaps do
  desc 'Generate Sitemaps'
  task generate: :environment do
    Rake::Task[ENV["GENERATE_SITEMAPS_COMMAND"]].invoke
    Account.find_each do |account|
      sitemap_path = Rails.root.join('public', 'sitemaps', account.full_domain, 'sitemap.xml.gz').to_s
      cloudinary_response = Cloudinary::Uploader.upload(
        sitemap_path,
        folder: "sitemaps/",
        public_id: "#{account.full_domain}_sitemap",
        overwrite: true,
        resource_type: "raw"
       )
       account.sitemap_url = cloudinary_response['secure_url']
       account.save!
    end
  end
end
