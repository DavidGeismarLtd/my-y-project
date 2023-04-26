require_dependency Rails.root.join('spec', 'factories', 'product.rb')
require_dependency Rails.root.join('spec', 'factories', 'account.rb')
require_dependency Rails.root.join('spec', 'factories', 'author.rb')
module Seed
  module RiseUp
    class CreateProductsService < ApplicationService
      attr_accessor :account

      def initialize(account:)
        self.account = account
      end

      def call
        [group, training_with_session_groups, training_without_session_groups].each do |learning_item|
          (Product.sessions_selection_modes.keys << nil).each do |sessions_selection_mode|
            Product.stripe_checkout_modes.keys.each do |stripe_checkout_mode|
              puts '----------------------------------------------------------------------------'
              puts generate_short_description(learning_item, sessions_selection_mode, stripe_checkout_mode)
              puts '----------------------------------------------------------------------------'
              product = FactoryBot.build(
                :product,
                account:,
                learning_item:,
                sessions_selection_mode:,
                stripe_checkout_mode:,
                yunoo_title: generate_yunoo_title(learning_item, sessions_selection_mode, stripe_checkout_mode),
                short_description: generate_short_description(learning_item, sessions_selection_mode,
                                                              stripe_checkout_mode),
                publication_status: 'published',
                stripe_live_product_id: nil,
                stripe_test_product_id: nil,
                stripe_test_price_id: nil,
                stripe_live_price_id: nil
              )
              product.save
            end
          end
        end
        # Create products for :
        # - rise_up_training with session group/without session group
        # - rise_up_group
        # in different states :
        # publication_status published, draft
        # checkout_type free, one_time_payment, subscription
      end

      def generate_short_description(learning_item, sessions_selection_mode, checkout_mode)
        "this product is for a #{learning_item.class} in #{sessions_selection_mode} / #{checkout_mode}"
      end

      def generate_yunoo_title(learning_item, sessions_selection_mode, checkout_mode)
        "#{learning_item.class} - #{sessions_selection_mode} - #{checkout_mode}"
      end

      def group
        @group ||= account.rise_up_groups.first
      end

      def training_without_session_groups
        @training_without_session_groups ||= account.rise_up_trainings.left_outer_joins(:session_groups).where(session_groups: { id: nil }).first
      end

      def training_with_session_groups
        @training_with_session_groups ||= account.rise_up_trainings.joins(:session_groups).first
      end
    end
  end
end
