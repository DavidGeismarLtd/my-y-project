# == Schema Information
#
# Table name: organizations
#
#  id                    :bigint           not null, primary key
#  learners_count        :integer
#  message               :text
#  name                  :string
#  phone                 :string
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  organization_owner_id :bigint
#
# Indexes
#
#  index_organizations_on_organization_owner_id  (organization_owner_id)
#
class Organization < ApplicationRecord
  belongs_to :organization_owner, foreign_key: :organization_owner_id, class_name: 'OrganizationOwner',
                                  optional: true
  has_many :organization_managers
  has_many :collaborators
  accepts_nested_attributes_for :organization_owner
  enum learners_count: { one: 'one', two_to_ten: 'two_to_ten', eleven_to_one_hundred: 'eleven_to_one_hundred',
                         more_than_one_hundred: 'more_than_one_hundred' }
end
