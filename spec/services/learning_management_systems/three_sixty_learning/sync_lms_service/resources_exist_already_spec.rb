# frozen_string_literal: true

require_relative 'sync_360_service_context'
require 'rails_helper'
describe SyncLmsService, skip: 'Skipping all tests in this file for now' do
  pending 'Marking all tests as pending'
  include_context 'sync_360_shared'
  context 'resources exist already' do
    before do
      setup_lms_calls_mocks
      resource
      described_class.call(account.id)
    end

    context 'program' do
      let(:resource) do
        create(
          :three_sixty_learning_program,
          account:,
          lms_id: '5f58f89755fcd368997fbcf9',
          lms_data: {
            _id: '5f58f89755fcd368997fbcf9',
            name: 'La Parodontologie avant update'
          }
        )
      end
      it 'updates the lms_data' do
        expect(ThreeSixtyLearning::Program.first.reload.lms_data['name']).to eq "Parodontologie\n"
      end
    end

    context 'skill' do
      let(:resource) do
        create(
          :skill,
          account:,
          yunoo_name: 'Skill 1',
          lms_id: '6047c9748dc7dd38d09799f7',
          lms_data: {
            _id: '6047c9748dc7dd38d09799f7',
            name: 'La Parodontologie avant update'
          }
        )
      end
      it 'updates the lms_data' do
        expect(Skill.first.reload.lms_data['name']).to eq 'programmation'
      end

      it 'does not update the yunoo_name' do
        expect(Skill.first.reload.yunoo_name).to eq 'Skill 1'
      end
    end
  end
end
