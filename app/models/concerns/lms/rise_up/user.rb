# frozen_string_literal: true

module Lms
  module RiseUp
    # 360Learning api utilities
    module User
      extend ActiveSupport::Concern

      def retrieve_from_lms
        account
          .lms_client
          .get_user(lms_id)
      end

      # def lms_client
      #   account.lms_client
      # end
      #
      # def add_to_groups_on_rise_up(groups = [])
      #   return if groups.blank?
      #
      #   groups.each do |group|
      #     lms_client.add_user_to_group(
      #       group._id,
      #       lms_email,
      #       {}
      #     )
      #   end
      # end
      #
      # def add_custom_fields_on_lms(lms_attributes = {})
      #   # HACK: until I understand the fucking problem
      #   # with 360learning api
      #   (lms_attributes[:values] || []).each do |custom_field|
      #     lms_client.add_custom_field_value(
      #       lms_attributes[:collection] || 'users',
      #       lms_attributes[:target_id] || lms_id,
      #       [custom_field]
      #     )
      #   end
      # end
      #
      # def update_on_lms(lms_attributes = {})
      #   lms_client.update_user(
      #     lms_attributes
      #   )
      # end
    end
  end
end
