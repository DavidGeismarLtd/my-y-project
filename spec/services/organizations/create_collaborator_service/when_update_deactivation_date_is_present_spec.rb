require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::CreateCollaboratorService do
  include_context 'create_collaborator_context'

  context 'when automatic_deletion is provided' do
    let(:automatic_deletion) { '12/12/2023' }
    before do
      allow_any_instance_of(Collaborator).to(
        receive(:update_on_lms)
        .with(
          toDeactivateAt: Date.parse(
            '12/12/2023'
          ).strftime('%Y-%m-%d')
        )
        .and_return(nil)
      )
    end
    context 'when create_collaborator_on_lms_from_import is false' do
      it 'does not call update_on_lms with deactivation date' do
        expect_any_instance_of(Collaborator).not_to(
          receive(:update_on_lms)
          .with(
            toDeactivateAt: Date.parse(
              '12/12/2023'
            ).strftime('%Y-%m-%d')
          )
        )
        subject
      end
    end

    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(Collaborator).to receive(:find_or_create_on_360).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      it 'calls update_on_lms with deactivation date' do
        expect_any_instance_of(Collaborator).to(
          receive(:update_on_lms)
          .with(
            toDeactivateAt: Date.parse(
              '12/12/2023'
            ).strftime('%Y-%m-%d')
          )
        )
        subject
      end
    end
  end
end
