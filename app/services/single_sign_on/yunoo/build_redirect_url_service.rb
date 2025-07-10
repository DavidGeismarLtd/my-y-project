# frozen_string_literal: true

module SingleSignOn
  module Yunoo
    # generates the sso redirect url
    class BuildRedirectUrlService < ApplicationService
      attr_accessor :user, :learning_item

      def initialize(learning_item:)
        self.learning_item = learning_item
      end

      def call
        case learning_item.class.to_s
        when 'Yunoo::Path'
          yunoo_path_path(learning_item)
        when 'Yunoo::Course'
          yunoo_course_path(learning_item)
        end
      end
    end
  end
end
