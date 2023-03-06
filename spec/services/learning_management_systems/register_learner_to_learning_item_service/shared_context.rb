RSpec.shared_context 'lms_item_registration_shared_context', shared_context: :metadata do
  I18n.locale = :fr
  let(:account) { create(:account, :with_global_config, :with_fr_language, lms_type: 'three_sixty_learning') }
  let(:shop) { create(:shop, account:) }
  let(:learner) { create(:user, :customer, account:, lms_id: 'random_360_id') }
  let(:product) { create(:product, account:, learning_item:) }
  let(:stripe_event) { create(:stripe_event, account:) }
  let(:user_locale) { :en }
  let(:payment_transaction) { nil }
  let(:program) { create(:program, account:) }

  subject do
    LearningManagementSystems::RegisterLearnerToLearningItemService.call(
      learner:,
      learning_item:,
      payment_transaction:,
      product:
    )
  end
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(nil)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(nil)
    moodle_enrolment = double(create: {})
    allow_any_instance_of(MoodleRb).to receive(:enrolments).and_return(moodle_enrolment)
  end
end
