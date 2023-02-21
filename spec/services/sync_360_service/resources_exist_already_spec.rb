# frozen_string_literal: true

require_relative 'sync_360_service_context'
require 'rails_helper'
describe SyncLmsService do
  include_context 'sync_360_shared'
  context 'resources exist already' do
    let!(:program) do
      create(
        :program,
        account:,
        lms_id: '5f58f89755fcd368997fbcf9',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'La Parodontologie avant update'
        }
      )
    end

    before do
      setup_lms_calls_mocks
      described_class.call(account.id)
    end

    it 'updates the lms_data' do
      expect(program.reload.lms_data['name']).to eq "Parodontologie\n"
    end
  end
end
