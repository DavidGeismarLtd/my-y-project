# == Schema Information
#
# Table name: organizations
#
#  id                                     :bigint           not null, primary key
#  allow_buy_budget                       :boolean          default(FALSE)
#  catalog_mode                           :string           default("default")
#  create_collaborator_on_lms_from_import :boolean          default(FALSE)
#  enable_collaborator_upload             :boolean          default(FALSE)
#  learners_count                         :string
#  management_mode                        :string           default("buy")
#  message                                :text
#  name                                   :string
#  phone                                  :string
#  created_at                             :datetime         not null
#  updated_at                             :datetime         not null
#  account_id                             :bigint
#  organization_owner_id                  :bigint
#
# Indexes
#
#  index_organizations_on_account_id             (account_id)
#  index_organizations_on_organization_owner_id  (organization_owner_id)
#
require 'rails_helper'

RSpec.describe Organization, type: :model do
  let(:account) { create(:account) }
  let(:organization) { create(:organization, account: account) }
  let(:learning_item) do
    create(
      :program,
      account: account
    )
  end
  describe '.in_organization_without_registration_to_learning_item' do
    let(:collaborator_1) do
      create(
        :collaborator,
        account: account
      )
    end
    let!(:organization_collaborator_1) do
      create(
        :organizations_user,
        user: collaborator_1,
        organization: organization
      )
    end

    it 'returns all collaborators without registrations' do
      collaborators = organization.collaborators_without_registration_to_learning_item(learning_item)
      expect(collaborators).to eq([collaborator_1])
    end
  end
end
