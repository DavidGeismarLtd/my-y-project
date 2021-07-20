class SuperAdmin < ApplicationRecord
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable

  def self.find_for_authentication(warden_conditions)
    where(email: warden_conditions[:email], account_id: account.id).first
  end
end
