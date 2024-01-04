module Yunoo
  class PathPolicy < BasePolicy
    def show?
      super() || user.has_access_to_learning_item?(record)
    end

    class Scope < PathPolicy
      attr_reader :user, :scope

      def initialize(user, scope)
        @user  = user
        @scope = scope
      end

      def resolve
        if @user.admin?
          @scope.all
        else
          @user.yunoo_paths
        end
      end
    end
  end
end
