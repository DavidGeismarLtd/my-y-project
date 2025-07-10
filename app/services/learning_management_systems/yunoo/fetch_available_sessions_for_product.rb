module LearningManagementSystems
  module Yunoo
    class FetchAvailableSessionsForProduct < ApplicationService
      attr_accessor :product

      # returns user
      def initialize(product:)
        self.product = product
      end

      def call
        []
      end
    end
  end
end
