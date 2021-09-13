class SuperAdmin < ApplicationRecord
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable

  def self.find_for_authentication(warden_conditions)
    where(email: warden_conditions[:email]).first
  end

  def admin?
    true
  end

  def super_admin?
    true
  end

  def manager?
    false
  end

  def account_owner?
    false
  end
end
