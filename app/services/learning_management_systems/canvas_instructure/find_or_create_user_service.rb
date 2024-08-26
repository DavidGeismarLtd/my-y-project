module LearningManagementSystems
  module CanvasInstructure
    class FindOrCreateUserService < ApplicationService
      attr_accessor :user, :locale

      def initialize(user:, locale:)
        self.locale = locale
        self.user = user
        super()
      end

      def call
        return user if find_user_on_canvas_instructure

        create_user_on_canvas_instructure
      end

      private

      def find_user_on_canvas_instructure
        FindUserService.call(user:)
      end

      def create_user_on_canvas_instructure
        CreateUserService.call(user:, locale:)
      end
    end
  end
end
