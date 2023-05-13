require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, lms_type: 'three_sixty_learning') }
    let(:shop) { create(:shop, account:) }
    let(:user) { create(:user, :customer, lms_id:, account:) }
    let(:locale) { :en }
    let(:author) { create(:author, account:) }
    let(:program) { create(:program, account:, author:) }
    let(:groups) { [] }
    subject do
      described_class.call(
        user:,
        groups:,
        locale:
      )
    end
    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    end

    context 'user already exists on 360Learning' do
      let(:lms_id) { '123' }
      before do
        allow(LearningManagementSystems::ThreeSixtyLearning::FindUserService).to receive(:call).with(user:).and_return({ id: '1' })
      end
      it 'should not call CreateUserService' do
        expect(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).not_to receive(:call)
        subject
      end
      context 'with groups' do
        let(:group) { create(:group, account:) }
        let(:groups) { [group] }
        it 'should call  AddUserToGroupsService with groups' do
          expect(LearningManagementSystems::ThreeSixtyLearning::AddUserToGroupsService).to receive(:call).with(user:,
                                                                                                               groups:)
          subject
        end
      end

      context 'without groups' do
        let(:groups) { [] }
        it 'shouldnt call anything' do
          expect(LearningManagementSystems::ThreeSixtyLearning::AddUserToGroupsService).not_to receive(:call)
          subject
        end
      end
    end

    context 'user doesnt exist on 360Learning' do
      let(:lms_id) { nil }
      before do
        allow(LearningManagementSystems::ThreeSixtyLearning::FindUserService).to receive(:call).and_raise(
          Learning360::ApiResponseError, 'user_not_found'
        )
      end

      context 'with groups' do
        let(:group) { create(:group, account:) }
        let(:groups) { [group] }
        context 'with groups explicitely passed' do
          it 'should call CreateUserService with the associated groups' do
            expect(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with(
              user:,
              attributes: {
                lang: locale,
                groups: ::ThreeSixtyLearning::Group.params_for_lms(groups)
              }
            )
            subject
          end
        end
        context 'with groups implicitely passed as group_id in attributes' do
          let(:attributes) { { group_id: group.id } }
          let(:groups) { [] }
          it 'should call CreateUserService with the associated groups' do
            expect(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with(
              user:,
              attributes: {
                lang: locale,
                groups: ::ThreeSixtyLearning::Group.params_for_lms([group])
              }
            )
            subject
          end
        end
        context 'with groups implicitely passed as group_id in attributes and groups explicitely passed' do
          let(:group_for_attributes) { create(:group, account:) }
          let(:attributes) { { group_id: group_for_attributes.id } }
          let(:group_explicit) { create(:group, account:) }
          let(:groups) { [group_explicit] }
          it 'should call CreateUserService with the associated groups' do
            expect(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with(
              user:,
              attributes: {
                lang: locale,
                groups: ::ThreeSixtyLearning::Group.params_for_lms([group_for_attributes, group_explicit])
              }
            )
            subject
          end
        end
      end

      context 'without groups' do
        let(:groups) { [] }
        it 'should call CreateUserService without the associated groups' do
          expect(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with(
            user:,
            attributes: {
              lang: locale,
              groups: ::ThreeSixtyLearning::Group.params_for_lms(groups)
            }
          )
          subject
        end
      end
    end
  end
end
