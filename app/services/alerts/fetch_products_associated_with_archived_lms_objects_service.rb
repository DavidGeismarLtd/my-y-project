module Alerts
  class FetchProductsAssociatedWithArchivedLmsObjectsService < ApplicationService
    attr_accessor :account

    def initialize(account:)
      self.account = account
    end

    def call
      problematic_products = []
      account.products.each do |product|
        archived_learning_item = nil
        archived_groups = []
        archived_learning_item = product.learning_item if product.learning_item&.lifecycle_archived?

        case account.lms_type
        when 'three_sixty_learning'
          product.three_sixty_learning_groups.each do |group|
            archived_groups << group if group.lifecycle_archived?
          end
        when 'rise_up'
          product.rise_up_groups.each do |group|
            archived_groups << group if group.lifecycle_archived?
          end
        when 'moodle'
          product.moodle_groups.each do |group|
            archived_groups << group if group.lifecycle_archived?
          end
        end

        next unless archived_learning_item || archived_groups.present?

        problematic_products << {
          product:,
          archived_learning_item:,
          archived_groups:
        }
      end

      problematic_products
    end
  end
end
