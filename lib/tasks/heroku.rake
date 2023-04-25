namespace :heroku do
  desc 'review app postdeploy script'
  task :review_app_setup do
    require 'dnsimple'
    require 'platform-api'
    puts 'starting postdeploy script'
    yunoo_domain = 'yunoo-review-apps.shop'.freeze

    # Environment variables are provided when specified in app.json
    # Heroku app names are default "<name>-pr-<pull request ID>"
    heroku_app_name = ENV['HEROKU_APP_NAME']
    dnsimple_account_id = ENV['DNSIMPLE_ACCOUNT_ID']

    # Extract out "pr-<pull request ID>" from default name
    # pr_number = heroku_app_name.match(/.*(pr-\d+)/).captures.first
    subdomain = "*"
    type = { type: 'CNAME' }
    dnsimple_client = Dnsimple::Client.new access_token: ENV['DNSIMPLE_ACCESS_TOKEN']
    heroku_client = PlatformAPI.connect_oauth ENV['HEROKU_PLATFORM_TOKEN']

    # Configure Custom Domain in Heroku
    hostname = [subdomain, yunoo_domain].join('.')
    begin
      sni_endpoint = heroku_client.sni_endpoint.create(heroku_app_name, {
        certificate_chain: ENV['SSL_CERTIFICATE_PUBLIC_KEY'],
        private_key: ENV['SSL_CERTIFICATE_PRIVATE_KEY']
      })
      heroku_client.domain.create(heroku_app_name, hostname: hostname, sni_endpoint: sni_endpoint["id"])
      heroku_domain = heroku_client.domain.info(heroku_app_name, hostname)["cname"]


      # Create CNAME record in DNSimple
      opts = type.merge({ name: subdomain, content: heroku_domain })
      # Query DNSimple to see if we already have a record.
      resp = dnsimple_client.zones.zone_records dnsimple_account_id, yunoo_domain, { filter: { name_like: subdomain } }

      # If no record found, create a new one
      if resp.total_entries == 0
        dnsimple_client.zones.create_zone_record dnsimple_account_id, yunoo_domain, opts
      # On changes or redeploy of the review app, update the record to the new heroku domain
      elsif resp.total_entries == 1
        record_id = resp.data[0].id
        dnsimple_client.zones.update_zone_record dnsimple_account_id, yunoo_domain, record_id, opts
      end
    rescue Excon::Error::UnprocessableEntity => e
      JSON.parse(e.response.data[:body])
    end
  end

  # DemoAccountCreationService.call(
  #   subdomain: "riseup-demo",
  #   account_owner_email: "davidgeismar+riseup-demo@yunoo.io",
  #   default_locale: "fr",
  #   lms_type: 'rise_up',
  #   enterprise_features: true
  # )

  desc 'seed one account for each lms_type'
  task seed_accounts: :environment do
    Account.lms_types.keys.each do |lms_type|
      DemoAccountCreationService.call(
        subdomain: "#{lms_type}-demo",
        account_owner_email: "davidgeismar+#{lms_type}-demo@yunoo.io",
        default_locale: "fr",
        lms_type:,
        enterprise_features: true,
        with_lms_sync: true
      )
    end
  end
end
