module LearningManagementSystems
  module ThreeSixtyLearning
    class FindOrCreateUserService < ApplicationService
      attr_accessor :user, :groups, :locale, :account, :attributes

      def initialize(user:, locale:, groups: [], attributes: {})
        self.user = user
        self.account = user.account
        self.groups = groups
        self.locale = locale
        self.attributes = attributes
        super()
      end

      def call
        add_user_to_groups if user.lms_id && all_groups.present?

        return if user.lms_id

        find_or_create_user_on_three_sixty
      end

      private

      def all_groups
        return (groups + [group_from_attributes]).uniq if group_from_attributes

        groups
      end

      def group_from_attributes
        ThreeSixtyLearning::Group.find_by_lms_id(attributes[:group_id])
      end

      def find_or_create_user_on_three_sixty
        find_user_on_three_sixty
      rescue Learning360::ApiResponseError => e
        raise e unless e.message == 'user_not_found'

        create_user_on_three_sixty
      end

      def find_user_on_three_sixty
        FindUserService.call(user:)
      end

      def create_user_on_three_sixty
        CreateUserService.call(user:, attributes: attributes.merge!(base_attributes))
      end

      def add_user_to_groups
        AddUserToGroupsService.call(user:, groups:)
      end

      def base_attributes
        {
          lang: locale,
          groups: ::ThreeSixtyLearning::Group.params_for_lms(all_groups)
        }
      end
    end
  end
end
