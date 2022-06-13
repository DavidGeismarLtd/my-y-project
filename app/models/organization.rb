# == Schema Information
#
# Table name: organizations
#
#  id                    :bigint           not null, primary key
#  learners_count        :string
#  manage_with_budget    :boolean          default(FALSE)
#  message               :text
#  name                  :string
#  phone                 :string
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint
#  organization_owner_id :bigint
#
# Indexes
#
#  index_organizations_on_account_id             (account_id)
#  index_organizations_on_organization_owner_id  (organization_owner_id)
#
class Organization < ApplicationRecord
  validates_uniqueness_of :name
  belongs_to :organization_owner, foreign_key: :organization_owner_id, class_name: 'OrganizationOwner',
                                  optional: true
  has_many :organization_managers
  has_many :organization_credits
  has_many :organizations_users
  has_many :users, through: :organizations_users
  has_many :valid_credits, -> { where(status: 'valid') }, class_name: 'OrganizationCredit'
  has_many :collaborators, lambda {
                             where(type: 'Collaborator')
                           }, class_name: 'Collaborator', through: :organizations_users, source: :user
  has_many :registrations, through: :collaborators
  has_many :training_budget_transactions
  accepts_nested_attributes_for :organization_owner
  belongs_to :account
  acts_as_tenant(:account)
  enum learners_count: { one: 'one', two_to_ten: 'two_to_ten', eleven_to_one_hundred: 'eleven_to_one_hundred',
                         more_than_one_hundred: 'more_than_one_hundred' }

  def collaborator_registrations_for(learning_item)
    registrations.where(
      learning_item: learning_item
    )
  end
end
