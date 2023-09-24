require_dependency Rails.root.join('spec', 'factories', 'product.rb')
require_dependency Rails.root.join('spec', 'factories', 'account.rb')
require_dependency Rails.root.join('spec', 'factories', 'author.rb')
module Seed
  class CreateProductsService < ApplicationService
    attr_accessor :account

    def initialize(account:)
      self.account = account
    end

    def call
      learning_item_seed.each do |learning_item|
        supported_session_selection_modes.each do |sessions_selection_mode|
          Product.acquisition_modes.keys.each do |acquisition_mode|
            save_product(learning_item, sessions_selection_mode, acquisition_mode)
          end
        end
      end
    end

    private

    def supported_session_selection_modes
      Product.sessions_selection_modes.keys
    end

    def save_product(learning_item, sessions_selection_mode, acquisition_mode)
      product = FactoryBot.build(
        :product,
        account:,
        learning_item:,
        sessions_selection_mode:,
        acquisition_mode:,
        yunoo_title: generate_yunoo_title(learning_item, sessions_selection_mode, acquisition_mode),
        short_description: generate_short_description(learning_item, sessions_selection_mode,
                                                      acquisition_mode),
        publication_status: 'published',
        stripe_live_product_id: nil,
        stripe_test_product_id: nil,
        stripe_test_price_id: nil,
        stripe_live_price_id: nil
      )
      product.save
    end

    def learning_item_seed
      []
    end

    def generate_short_description(learning_item, sessions_selection_mode, checkout_mode)
      "this product is for a #{learning_item.class} in #{sessions_selection_mode} / #{checkout_mode}"
    end

    def generate_yunoo_title(learning_item, sessions_selection_mode, checkout_mode)
      "#{learning_item.class} - #{sessions_selection_mode} - #{checkout_mode}"
    end
  end
end
