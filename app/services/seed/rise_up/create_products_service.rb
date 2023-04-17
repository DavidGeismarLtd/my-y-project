module Seed
  module RiseUp
    class CreateProductsService < ApplicationService
      attr_accessor :account

      def initialize(account:)
        self.account = account
      end

      def call
        account.rise
        # Create products for :
        # - rise_up_training with session group/without session group
        # - rise_up_group
        # in different states :
        # publication_status published, draft
        # checkout_type free, one_time_payment, subscription
      end

      def group
        @group ||= account.rise_up_groups.first
      end

      def training_without_session_groups
        @training_without_session_groups = account.rise_up_trainings.missing(:session_groups).first
      end

      def training_with_session_groups
        @training_with_session_groups = account.rise_up_trainings.joins(:session_groups).first
      end
    end
  end
end
