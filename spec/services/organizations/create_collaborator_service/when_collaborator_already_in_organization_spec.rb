require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::CreateCollaboratorService do
  include_context 'create_collaborator_context'

  context 'when collaborator already in organization' do
    let(:create_collaborator_on_lms_from_import) { false }
    let(:collaborator) do
      create(:collaborator, email: 'dageismar@gmail.com', account: account)
    end
    let!(:collaborator_organization) do
      create(
        :organizations_user,
        user: collaborator,
        organization: organization
      )
    end
    it 'raises an error' do
      expect { subject }.to raise_error(Organizations::ExistingCollabatorError)
    end
  end
end
