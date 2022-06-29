
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :app_options do
  desc 'add b2b feature'
  task create_enterprise: :environment do
    app_option = AppOption.create(
      name: 'enterprise'
    )
  end
end
