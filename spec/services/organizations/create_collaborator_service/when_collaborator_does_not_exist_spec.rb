require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::CreateCollaboratorService do
  include_context 'create_collaborator_context'

  context 'when collaborator does not exist' do
    context 'when create_collaborator_on_lms_from_import is false' do
      let(:create_collaborator_on_lms_from_import) { false }
      it 'creates the collaborator in the database' do
        expect { subject }.to change { Collaborator.count }.by(1)
      end
    end
    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(Collaborator).to receive(:find_or_create_on_360).and_return(nil)
        allow_any_instance_of(Learning360::Client).to receive(:add_custom_field_value).and_return(nil)
        allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      it 'creates the collaborator on lms' do
        expect_any_instance_of(Collaborator).to receive(:find_or_create_on_360).with(
          raw_data
        )
        subject
      end
    end
  end
end
