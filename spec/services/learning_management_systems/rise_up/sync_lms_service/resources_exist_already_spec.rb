# frozen_string_literal: true

require_relative 'sync_service_context'
require 'rails_helper'
describe SyncLmsService do
  include_context 'sync_rise_up_shared'
  context 'resources exist already' do
    let!(:rise_up_training) do
      create(
        :rise_up_training,
        account:,
        lms_id: '570833',
        lms_data: {
          id: 570_833,
          title: 'Prez'
        }
      )
    end

    before do
      setup_lms_calls_mocks
      described_class.call(account.id)
    end

    it 'updates the lms_data' do
      expect(rise_up_training.reload.lms_data['title']).to eq "Présentation de la plateforme d'un apprenant"
    end
  end
end
