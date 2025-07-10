# app/policies/dashboard_policy.rb
class CheckoutPolicy < Struct.new(:user, :record)
  def create?
    return false if user&.admin?

    true
  end
end
