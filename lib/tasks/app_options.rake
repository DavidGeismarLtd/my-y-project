
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :app_options do
  desc 'add b2b feature'
  task create_enterprise: :environment do
    app_option = AppOption.create(
      name: 'enterprise'
    )
    demo = Account.find_by_name('Demo')

    AppOptionsSubscription.create(
      account: demo,
      app_option: app_option
    )
  end
end
