# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for training_paths
    module Partner
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_partner, account)
          upsert(
            {
              lms_id: lms_partner.id,
              lms_name: lms_partner.name,
              lms_data: lms_partner,
              account_id: account.id
            },
            unique_by: %i[lms_id account_id]
          )
        end
      end
    end
  end
end
