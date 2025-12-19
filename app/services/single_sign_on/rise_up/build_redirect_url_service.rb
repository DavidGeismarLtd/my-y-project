# frozen_string_literal: true

module SingleSignOn
  module RiseUp
    # generates the sso redirect url
    class BuildRedirectUrlService < ApplicationService
      attr_accessor :user, :learning_item

      def initialize(user:, learning_item:)
        self.user = user
        self.learning_item = learning_item
      end

      def call
        if learning_item
          case learning_item_type
          when 'RiseUp::Training', 'RiseUp::SessionGroup'
            "#{lms_base_url}/Training/view/#{learning_item_id}?jwttoken=#{token}"
          when 'RiseUp::TrainingPath'
            "#{lms_base_url}/Training/trainingpaths?jwttoken=#{token}"
          when 'RiseUp::Group'
            "#{lms_base_url}/Catalog?jwttoken=#{token}"
          when 'RiseUp::Session'
            training = learning_item.training
            "#{lms_base_url}/Training/view/#{training.lms_id}?jwttoken=#{token}"
          end
        else
          "#{lms_base_url}?jwttoken=#{token}"
        end
      end

      private

      def learning_item_type
        learning_item.class.to_s
      end

      def learning_item_id
        return learning_item.training.lms_id if learning_item.is_a?(::RiseUp::SessionGroup)

        learning_item.lms_id
      end

      def lms_base_url
        global_config.rise_up_base_url.chomp('/')
      end

      def global_config
        @global_config ||= user.account.global_config
      end

      def token
        ::RiseUp::JwtService.new(user).token
      end
    end
  end
end
