# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for training_paths
    module TrainingPath
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_training_path, account)
          upsert(
            {
              lms_id: lms_training_path.id,
              lms_name: lms_training_path.title,
              lms_data: lms_training_path,
              account_id: account.id
            },
            unique_by: %i[lms_id account_id]
          )
        end
      end
    end
  end
end
