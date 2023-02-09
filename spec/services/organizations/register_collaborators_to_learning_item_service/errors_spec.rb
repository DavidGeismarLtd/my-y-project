require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::RegisterCollaboratorsToLearningItemService do
  include_context 'register_collaborators_to_learning_item_context'

  context 'when errors' do
    # still needs to fix this
    it 'rescues RegisterCollaboratorToLearningItemError and sends a recap email' do
      error = Organizations::RegisterCollaboratorToLearningItemError.new(
        'boom',
        collaborator1,
        program,
        product
      )
      allow(
        Organizations::CreateAndRegisterCollaboratorToLearningItemService
      ).to receive(:call)
        .and_raise(error)

      expect(Organizations::RegisterCollaboratorsMailer).to receive(:with).with({
                                                                                  organization_owner:,
                                                                                  errors: [error],
                                                                                  successes: []
                                                                                })
      subject
    end
  end
end
