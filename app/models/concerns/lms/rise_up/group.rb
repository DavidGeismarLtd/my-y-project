# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for groups
    module Group
      extend ActiveSupport::Concern
      # def lms_access_url
      #   tenant_lms_base_url = ActsAsTenant.current_tenant.global_config.three_sixty_learning_base_url
      #   lms_base_url = 'https://app.360learning.com/'
      #   lms_base_url = tenant_lms_base_url if tenant_lms_base_url.present?
      #
      #   "#{lms_base_url}group/#{_id}/home"
      # end

      # def retrieve_from_lms
      #   account
      #     .lms_client
      #     .get_group(_id)
      # end

      class_methods do
        # upon creation of user on 360 we can directly add him to the groups he's supposed to be part of
        # def params_for_lms(groups = [])
        #   return unless groups
        #
        #   groups.each_with_object({}).with_index do |(group, hash), index|
        #     index += 1
        #     hash[index.to_s] = group._id
        #   end
        # end

        def create_or_update_from_rise_up(lms_group, account_id)
          find_by_lms_id_and_upsert(
            lms_group.id,
            lms_data: lms_group,
            lms_id: lms_group._id,
            account_id:,
            training_id: ::RiseUp::Training.find_by(
              lms_id: lms_session.idtraining,
              account_id:
            )
          )
        end

        def find_by_lms_id_and_upsert(lms_id, attributes = {})
          group = find_by(
            lms_id:,
            account_id: attributes[:account_id]
          )
          return create!(attributes) unless group

          group.update!(attributes)
          group
        end
      end
    end
  end
end
