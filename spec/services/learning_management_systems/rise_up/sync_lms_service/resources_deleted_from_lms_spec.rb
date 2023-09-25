# frozen_string_literal: true

require_relative 'sync_service_context'
require 'rails_helper'
describe SyncLmsService do
  include_context 'sync_rise_up_shared'
  context 'resources deleted from LMS' do
    let!(:group) do
      create(
        :rise_up_group,
        account:
      )
    end
    let!(:training) do
      create(
        :rise_up_training,
        account:,
        lms_id: '570833',
        lms_data: {
          id: 570_833,
          name: "Présentation de la plateforme d'un apprenant"
        }
      )
    end
    let!(:skill) do
      create(
        :skill,
        account:,
        lms_id: 12,
        lms_data: {
          id: 12,
          name: 'skill 2'
        }
      )
    end

    let!(:module) do
      create(
        :rise_up_module,
        account:,
        training:,
        lms_id: '668944',
        lms_data: {
          id: 668_944,
          idtraining: 570_833,
          name: 'Introduction à Rise Up Academy'
        }
      )
    end
    before do
      setup_lms_calls_mocks
    end
    context 'resources were deleted from LMS but still exist in database' do
      let(:rise_up_trainings) { [] }
      let(:rise_up_groups) { [] }
      let(:rise_up_skills) { [] }
      let(:rise_up_modules) { [] }
      let(:rise_up_groups) { [] }
      let(:rise_up_sessions_groups) { [] }
      it 'removes the training archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          RiseUp::Training.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end

      it 'removes the group archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          RiseUp::Group.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end

      it 'removes the skill archived on LMS in the current db' do
        expect { described_class.call(account.id)  }.to change {
          Skill.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end

      it 'removes the module archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          RiseUp::Module.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end
    end

    # context 'with some resources deleted from LMS but some still there' do
    #   before do
    #     create(
    #       :rise_up_group,
    #       account:,
    #       lms_id: '5f7c123b0aa8974e155335',
    #       lms_data: {
    #         _id: '5f760c3b0aa8974e155335',
    #         name: 'Les aeurs yunoo avant update'
    #       }
    #     )
    #     create(
    #       :rise_up_training,
    #       account:,
    #       lms_id: '5f76023b0aa8974e155335',
    #       lms_data: {
    #         _id: '5f58f855fcd368997fbcf9',
    #         name: 'La Pantologie avant update'
    #       }
    #     )
    #     create(
    #       :skill,
    #       account:,
    #       lms_id: '5f76023b0aa8974e155335',
    #       yunoo_name: 'randomskill',
    #       lms_data: {
    #         _id: '5f58f855fcd368997fbcf9',
    #         name: 'some ill'
    #       }
    #     )
    #     create(
    #       :rise_up_module,
    #       account:,
    #       lms_id: '5f760c120aa8974e155335',
    #
    #       lms_data: {
    #         _id: '5f58f895fcd368997fbcf9',
    #         name: 'some course'
    #       }
    #     )
    #   end
    #   it 'removes the training archived on LMS in the current db' do
    #     expect { described_class.call(account.id) }.to change {
    #       RiseUp::Training.count
    #     }.from(2).to(1)
    #   end
    #
    #   it 'removes the group archived on LMS in the current db' do
    #     expect { described_class.call(account.id) }.to change {
    #       RiseUp::Group.count
    #     }.from(2).to(1)
    #   end
    #
    #   it 'removes the skill archived on LMS in the current db' do
    #     expect { described_class.call(account.id)  }.to change {
    #       Skill.count
    #     }.from(2).to(1)
    #   end
    #
    #   it 'removes the module archived on LMS in the current db' do
    #     expect { described_class.call(account.id) }.to change {
    #       RiseUp::Module.count
    #     }.from(2).to(1)
    #   end
    # end
  end
end
