# frozen_string_literal: true

require_relative 'sync_360_service_context'
require 'rails_helper'
describe Sync360Service do
  include_context 'sync_360_shared'
  context 'resources exist already' do
    let(:group) do
      create(
        :group,
        account: account,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f760c123b0aa8974e155335',
          name: 'Les auteurs yunoo avant update'
        }
      )
    end

    let(:program) do
      create(
        :program,
        account: account,
        lms_id: '5f58f89755fcd368997fbcf9',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'La Parodontologie avant update'
        }
      )
    end

    before do
      program.groups << group
      setup_lms_calls_mocks
      described_class.call(account.id)

      program.reload
      group.reload
    end

    it 'updates the program lms_data' do
      expect(program.lms_data['name']).to eq "Parodontologie\n"
    end

    it 'updates the program group association' do
      expect(program.groups.first.lms_data['_id']).to eq '5f760c123b0aa8974e155335'
    end

    it 'updates the group' do
      expect(group.lms_data['name']).to eq 'Les auteurs  de yunoo'
    end
  end
end
