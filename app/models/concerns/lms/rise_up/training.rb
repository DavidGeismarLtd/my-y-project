# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for programs
    module Training
      extend ActiveSupport::Concern
      class_methods do
        # TODO: check if this is actually doing what we want
        # if yest all LMSs should implement that ahah
        def upsert_from_rise_up(lms_training, account)
          upsert(
            {
              lms_id: lms_training.id,
              lms_name: lms_training.title,
              lms_data: lms_training,
              account_id: account.id
            },
            unique_by: %i[lms_id account_id]
          )
        end
      end
    end
  end
end
