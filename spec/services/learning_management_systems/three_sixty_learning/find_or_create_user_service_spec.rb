require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr,
             lms_type: 'three_sixty_learning')
    end
    let(:shop) { create(:shop, account:) }
    let(:user) { create(:user, :customer, lms_id:, account:) }
    let(:locale) { :en }
    let(:author) { create(:author, account:) }
    let(:program) { create(:three_sixty_learning_program, account:, author:) }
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
        let(:group) { create(:three_sixty_learning_group, account:) }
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
        let(:group) { create(:three_sixty_learning_group, account:) }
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
