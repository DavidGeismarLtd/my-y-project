require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::CreateCollaboratorService do
  include_context 'create_collaborator_context'

  context 'when custom field is provided and present in db' do
    let(:raw_data) do
      {
        'email' => 'dageismar@gmail.com',
        'first_name' => 'David',
        'last_name' => 'GEISMAR',
        'custom_field_test' => 'bravo'
      }
    end
    let!(:database_custom_field) do
      create(
        :three_sixty_learning_custom_field,
        account:,
        lms_name: 'custom_field_test',
        lms_id: 'random_lms_id'
      )
    end
    context 'when create_collaborator_on_lms_from_import is false' do
      it 'does not call add_custom_fields_on_lms with custom field' do
        expect(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).not_to(
          receive(:call)
        )
        subject
      end
    end

    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(described_class).to receive(:find_or_create_user_on_lms).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      it 'calls add_custom_fields_on_lms with custom_field' do
        expect(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).to(
          receive(:call)
          .with(
            user: an_instance_of(Collaborator),
            attributes: {
              values: [{
                'customFieldId' => 'random_lms_id',
                'value' => 'bravo'
              }]
            }
          )
        )
        subject
      end
    end
  end

  context 'with two custom fields present in db' do
    let(:raw_data) do
      {
        'email' => 'dageismar@gmail.com',
        'first_name' => 'David',
        'last_name' => 'GEISMAR',
        'custom_field_test_1' => 'bravo',
        'custom_field_test_2' => 'echec'
      }
    end
    let!(:database_custom_field_1) do
      create(
        :three_sixty_learning_custom_field,
        account:,
        lms_name: 'custom_field_test_1',
        lms_id: 'random_lms_id_1'
      )
    end
    let!(:database_custom_field_2) do
      create(
        :three_sixty_learning_custom_field,
        account:,
        lms_name: 'custom_field_test_2',
        lms_id: 'random_lms_id_2'
      )
    end
    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(described_class).to receive(:find_or_create_user_on_lms).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      let(:expected_custom_fields_params) do
        [
          {
            'customFieldId' => 'random_lms_id_1',
            'value' => 'bravo'
          },
          {
            'customFieldId' => 'random_lms_id_2',
            'value' => 'echec'
          }
        ]
      end
      it 'calls add_custom_fields_on_lms with 2 custom_fields' do
        expect(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).to(
          receive(:call)
          .with(
            user: an_instance_of(Collaborator),
            attributes: {
              values: expected_custom_fields_params
            }
          )
        )
        subject
      end
    end
  end

  context 'when custom field is provided and absent from db' do
    let(:raw_data) do
      {
        'email' => 'dageismar@gmail.com',
        'first_name' => 'David',
        'last_name' => 'GEISMAR',
        'custom_field_test' => 'bravo'
      }
    end

    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(described_class).to receive(:find_or_create_user_on_lms).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      it 'does not calls add_custom_fields_on_lms with custom_field' do
        expect(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).not_to(
          receive(:call)
        )
        subject
      end
    end
  end
end
