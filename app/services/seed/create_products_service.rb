require_dependency Rails.root.join('spec', 'factories', 'product.rb')
require_dependency Rails.root.join('spec', 'factories', 'account.rb')
require_dependency Rails.root.join('spec', 'factories', 'author.rb')
require_dependency Rails.root.join('spec', 'factories', 'price_tier.rb')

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
      trait = "with_acquisition_mode_#{acquisition_mode}".to_sym
      product = FactoryBot.create(
        :product,
        trait,
        account:,
        learning_item:,
        sessions_selection_mode:,
        acquisition_mode:,
        yunoo_title: generate_yunoo_title(learning_item, sessions_selection_mode, acquisition_mode),
        short_description: generate_short_description(learning_item, sessions_selection_mode,
                                                      acquisition_mode),
        publication_status: publish_in_all_locales,
        stripe_live_product_id: nil,
        stripe_test_product_id: nil,
        stripe_test_price_id: nil,
        stripe_live_price_id: nil
      )
    end

    def publish_in_all_locales
      account.available_languages_codes.each_with_object({}) do |language_code, hash|
        hash[language_code] = true
      end
    end

    def product_attributes
      product_base_attributes.merge(product_translatable_attributes)
    end

    def product_base_attributes; end

    def product_translatable_attributes
      account.available_languages_codes.each_with_object({}) do |language_code, hash|
        short_desc = generate_short_description(learning_item, sessions_selection_mode, acquisition_mode)
        hash["yunoo_title_#{language_code}"] =
          generate_yunoo_title(learning_item, sessions_selection_mode, acquisition_mode)
        hash["short_description_#{language_code}"] = short_desc
        hash["description_#{language_code}"] = short_desc
        hash["headline_#{language_code}"] = short_desc
      end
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
