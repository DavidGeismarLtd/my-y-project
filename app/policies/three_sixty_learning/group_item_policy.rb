# TODO: add Riseup policies !
module ThreeSixtyLearning
  class GroupItemPolicy < BasePolicy
    def new?
      super && is_account_manager?
    end

    def create?
      super && is_account_manager?
    end

    def edit?
      super && is_account_manager?
    end

    def update?
      super && is_account_manager?
    end

    def destroy?
      super && is_account_manager?
    end
  end
end
