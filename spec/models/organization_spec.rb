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
      binding.pry
      expect(collaborators).to eq([collaborator_1])
    end
  end
end
