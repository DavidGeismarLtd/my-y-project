# frozen_string_literal: true

require_relative 'sync_360_service_context'
require 'rails_helper'
describe SyncLmsService, skip: 'skip for now' do
  pending 'Marking all tests as pending'
  include_context 'sync_360_shared'
  context 'resources deleted from LMS' do
    before do
      create(
        :three_sixty_learning_group,
        account:,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f760c123b0aa8974e155335',
          name: 'Les auteurs yunoo avant update'
        }
      )
      create(
        :three_sixty_learning_program,
        account:,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'La Parodontologie avant update'
        }
      )
      create(
        :skill,
        account:,
        lms_id: '5f760c123b0aa8974e155335',
        lms_data: {
          _id: '5f58f89755fcd368997fbcf9',
          name: 'some skill'
        }
      )
      create(:three_sixty_learning_course, account:,
                                           lms_id: '5f760c123b0aa8974e155335',
                                           lms_data: {
                                             _id: '5f58f89755fcd368997fbcf9',
                                             name: 'some skill'
                                           })
      setup_lms_calls_mocks
    end
    context 'resources were deleted from LMS but still exist in database' do
      let(:lms_program_templates) { [] }
      let(:lms_groups) { [] }
      let(:lms_skills) { [] }
      let(:lms_courses) { [] }
      let(:lms_sessions) { [] }
      it 'removes the program archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          ThreeSixtyLearning::Program.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end

      it 'removes the group archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          ThreeSixtyLearning::Group.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end

      it 'removes the skill archived on LMS in the current db' do
        expect { described_class.call(account.id)  }.to change {
          Skill.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end

      it 'removes the course archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          ThreeSixtyLearning::Course.where(lifecycle: 'archived').count
        }.from(0).to(1)
      end
    end

    context 'with some resources deleted from LMS but some still there' do
      before do
        create(
          :three_sixty_learning_group,
          account:,
          lms_id: '5f7c123b0aa8974e155335',
          lms_name: 'Les auteurs yunoo avant update',
          lms_data: {
            _id: '5f760c3b0aa8974e155335',
            name: 'Les aeurs yunoo avant update'
          }
        )
        create(
          :three_sixty_learning_program,
          lms_name: 'La Pantologie avant update',
          account:,
          lms_id: '5f76023b0aa8974e155335',
          lms_data: {
            _id: '5f58f855fcd368997fbcf9',
            name: 'La Pantologie avant update'
          }
        )
        create(
          :skill,
          account:,
          lms_id: '5f76023b0aa8974e155335',
          yunoo_name: 'randomskill',
          lms_data: {
            _id: '5f58f855fcd368997fbcf9',
            name: 'some ill'
          }
        )
        create(:three_sixty_learning_course, account:,
                                             lms_id: '5f760c120aa8974e155335',

                                             lms_data: {
                                               _id: '5f58f895fcd368997fbcf9',
                                               name: 'some course'
                                             })
      end
      it 'archives the program archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          ThreeSixtyLearning::Program.where(lifecycle: 'live').count
        }.from(2).to(1)
      end

      it 'removes the group archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          ThreeSixtyLearning::Group.where(lifecycle: 'live').count
        }.from(2).to(1)
      end

      it 'removes the skill archived on LMS in the current db' do
        expect { described_class.call(account.id)  }.to change {
          Skill.where(lifecycle: 'live').count
        }.from(2).to(1)
      end

      it 'removes the course archived on LMS in the current db' do
        expect { described_class.call(account.id) }.to change {
          ThreeSixtyLearning::Course.where(lifecycle: 'live').count
        }.from(2).to(1)
      end
    end
  end
end
