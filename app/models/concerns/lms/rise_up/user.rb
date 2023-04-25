# frozen_string_literal: true

module Lms
  module RiseUp
    module User
      extend ActiveSupport::Concern

      def retrieve_from_lms
        account
          .lms_client
          .get_user(lms_id)
      end
    end
  end
end
