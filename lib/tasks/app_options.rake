
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :app_options do
  desc 'add b2b feature'
  task :add_enterprise_features, %i[account_name] => [:environment] do |_task, args|
    app_option = AppOption.create(
      name: 'enterprise'
    )
    account = Account.find_by_name(args[:account_name])

    AppOptionsSubscription.create(
      account: account,
      app_option: app_option
    )
  end
end
