# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for groups
    module Group
      extend ActiveSupport::Concern

      class_methods do
        def upsert_from_rise_up(lms_group, account)
          upsert(
            {
              lms_id: lms_group.id,
              lms_data: lms_group,
              lms_name: lms_group.name,
              account_id: account.id
            },
            unique_by: %i[lms_id account_id]
          )
        end
      end
    end
  end
end
