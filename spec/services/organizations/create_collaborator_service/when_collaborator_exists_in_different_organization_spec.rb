require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::CreateCollaboratorService do
  include_context 'create_collaborator_context'

  context 'when collaborator exists in different organization' do
    before do
      create(
        :collaborator,
        account: account,
        email: 'dageismar@gmail.com'
      )
    end
    context 'when create_collaborator_on_lms_from_import is false' do
      let(:create_collaborator_on_lms_from_import) { false }
      it 'creates the collaborator in the database' do
        expect { subject }.to change { OrganizationsUser.count }.by(1)
      end
    end
  end
end
