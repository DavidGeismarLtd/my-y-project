# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for groups
    module Module
      extend ActiveSupport::Concern

      # def retrieve_from_lms
      #   account
      #     .lms_client
      #     .get_course(_id)
      # end

      class_methods do
        # what about position and duration ?
        # we get them from the rise up api
        def create_or_update_from_rise_up(lms_module, account_id)
          find_by_lms_id_and_upsert(
            lms_module.id,
            lms_data: lms_module,
            yunoo_title: lms_module.title,
            description: Nokogiri::HTML(lms_module.description).xpath('//text()').to_s.strip,
            account_id:,
            rise_up_training_id: ::RiseUp::Training.find_by(
              lms_id: lms_module.idtraining,
              account_id:
            ).id
          )
        end

        def find_by_lms_id_and_upsert(lms_id, attributes = {})
          # using local_module because module is protected key word in ruby
          # local_module refers to the bdd representation of a rise up module
          local_module = find_by(
            lms_id:,
            account_id: attributes[:account_id]
          )
          if local_module
            local_module.update!(attributes)
            local_module
          else
            create!(
              attributes.merge(
                yunoo_title: attributes[:lms_data].title,
                account_id: attributes[:account_id],
                lms_id:
              )
            )
          end
        end
      end
    end
  end
end
