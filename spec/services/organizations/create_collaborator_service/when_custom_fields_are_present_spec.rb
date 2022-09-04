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
        :custom_field,
        account: account,
        name: 'custom_field_test',
        lms_id: 'random_lms_id'
      )
    end
    context 'when create_collaborator_on_lms_from_import is false' do
      it 'does not call add_custom_fields_on_lms with custom field' do
        expect_any_instance_of(Collaborator).not_to(
          receive(:add_custom_fields_on_lms)
        )
        subject
      end
    end

    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(Collaborator).to receive(:find_or_create_on_360).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      it 'calls add_custom_fields_on_lms with custom_field' do
        expect_any_instance_of(Collaborator).to(
          receive(:add_custom_fields_on_lms)
          .with(
            values: [{
              'customFieldId' => 'random_lms_id',
              'value' => 'bravo'
            }]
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
        :custom_field,
        account: account,
        name: 'custom_field_test_1',
        lms_id: 'random_lms_id_1'
      )
    end
    let!(:database_custom_field_2) do
      create(
        :custom_field,
        account: account,
        name: 'custom_field_test_2',
        lms_id: 'random_lms_id_2'
      )
    end
    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(Collaborator).to receive(:find_or_create_on_360).and_return(nil)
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
        expect_any_instance_of(Collaborator).to(
          receive(:add_custom_fields_on_lms)
          .with(
            values: expected_custom_fields_params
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
        allow_any_instance_of(Collaborator).to receive(:find_or_create_on_360).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      it 'does not calls add_custom_fields_on_lms with custom_field' do
        expect_any_instance_of(Collaborator).not_to(
          receive(:add_custom_fields_on_lms)
        )
        subject
      end
    end
  end
end
