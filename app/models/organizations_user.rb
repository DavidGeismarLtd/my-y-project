# == Schema Information
#
# Table name: organizations_users
#
#  id              :bigint           not null, primary key
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  organization_id :bigint           not null
#  user_id         :bigint           not null
#
# Indexes
#
#  index_organizations_users_on_organization_id              (organization_id)
#  index_organizations_users_on_organization_id_and_user_id  (organization_id,user_id) UNIQUE
#  index_organizations_users_on_user_id                      (user_id)
#
class OrganizationsUser < ApplicationRecord
  belongs_to :organization
  belongs_to :user

  validates :organization_id, uniqueness: { scope: :user_id }
end
