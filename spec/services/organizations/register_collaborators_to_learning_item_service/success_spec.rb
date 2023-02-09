require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::RegisterCollaboratorsToLearningItemService do
  include_context 'register_collaborators_to_learning_item_context'

  context 'when success' do
    context 'with one collaborator' do
      it 'calls CreateAndRegisterCollaboratorToLearningItemService with correct arg once' do
        expect(
          Organizations::CreateAndRegisterCollaboratorToLearningItemService
        ).to receive(:call).with({
                                   organization:,
                                   collaborator: collaborator1,
                                   product:,
                                   learning_item: program,
                                   locale: 'fr'
                                 }).once
        subject
      end
      it 'sends a recap email' do
        expect(Organizations::RegisterCollaboratorsMailer).to receive(:with).with({
                                                                                    organization_owner:,
                                                                                    errors: [],
                                                                                    successes: [an_instance_of(OpenStruct)]
                                                                                  })
        subject
      end
    end
    context 'with two collaborators' do
      let(:collaborator_ids) { [collaborator1.id, collaborator2.id] }
      it 'calls CreateAndRegisterCollaboratorToLearningItemService with correct arg twice' do
        expect(
          Organizations::CreateAndRegisterCollaboratorToLearningItemService
        ).to receive(:call).twice
        subject
      end

      it 'sends a recap email' do
        expect(Organizations::RegisterCollaboratorsMailer).to receive(:with).with({
                                                                                    organization_owner:,
                                                                                    errors: [],
                                                                                    successes: [
                                                                                      an_instance_of(OpenStruct), an_instance_of(OpenStruct)
                                                                                    ]
                                                                                  })
        subject
      end
    end
  end
end
