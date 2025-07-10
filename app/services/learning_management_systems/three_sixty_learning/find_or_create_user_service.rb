module LearningManagementSystems
  module ThreeSixtyLearning
    class FindOrCreateUserService < ApplicationService
      attr_accessor :user, :groups, :locale, :account, :attributes

      def initialize(user:, locale: 'fr', groups: [], attributes: {})
        self.user = user
        self.account = user.account
        self.groups = groups
        self.locale = locale
        self.attributes = attributes
        super()
      end

      def call
        add_user_to_groups if user.lms_id && groups.present?

        return if user.lms_id

        find_or_create_user_on_three_sixty
      end

      private

      def find_or_create_user_on_three_sixty
        find_user_on_three_sixty
        add_user_to_groups
      rescue Learning360::ApiResponseError => e
        raise e unless e.message == 'user_not_found'

        create_user_on_three_sixty
      end

      def find_user_on_three_sixty
        FindUserService.call(user:)
      end

      def create_user_on_three_sixty
        puts '-----------------create_user_on_three_sixty-----------------'
        CreateUserService.call(user:, attributes: attributes.merge!(base_attributes))
        puts '-----------------end create_user_on_three_sixty-----------------'
      end

      def add_user_to_groups
        puts '-----------------add_user_to_groups-----------------'
        puts "-------------------- user: #{user.inspect} -------------------"
        puts "--------------------groups: #{groups.inspect}------------------"
        AddUserToGroupsService.call(user:, groups:)
        puts '-----------------end add_user_to_groups-----------------'
      end

      def base_attributes
        {
          lang: locale,
          groups: ::ThreeSixtyLearning::Group.params_for_lms(groups)
        }
      end
    end
  end
end
