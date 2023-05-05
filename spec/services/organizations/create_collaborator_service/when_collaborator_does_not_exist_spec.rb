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
      let(:create_collaborator_on_lms_from_import) { true }
      context 'when account is three_sixty_learning' do
        before do
          allow_any_instance_of(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(
            attributes: raw_data,
            user: anything,
            groups: anything,
            locale: 'fr'
          )
        end
        let(:lms_type) { 'three_sixty_learning' }
        it 'creates the collaborator on three sixty learning' do
          expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(
            attributes: raw_data,
            user: anything,
            groups: anything,
            locale: 'fr'
          )
          subject
        end
      end
      context 'when account is moodle' do
        before do
          allow_any_instance_of(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with(
            user: an_instance_of(Collaborator)
          )
        end
        let(:lms_type) { 'moodle' }
        it 'creates the collaborator on moodle' do
          expect(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with(
            user: an_instance_of(Collaborator)
          )
          subject
        end
      end
    end
  end
end
