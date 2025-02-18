require 'rails_helper'

RSpec.shared_context 'lms_item_registration_shared_context', shared_context: :metadata do
  I18n.locale = :fr
  let(:lms_type) { 'three_sixty_learning' }
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, lms_type:)
  end
  let(:shop) { create(:shop, account:) }
  let(:learner) { create(:user, :customer, account:, lms_id: 'random_360_id') }
  let(:product) { create(:product, account:, learning_item:, product_access_period_in_days: nil) }
  let(:stripe_event) { create(:stripe_event, account:) }
  let(:user_locale) { :en }
  let(:payment_transaction) { nil }
  let(:program) { create(:three_sixty_learning_program, account:) }
  let(:subscription) { nil }
  subject do
    LearningManagementSystems::RegisterLearnerToLearningItemService.call(
      learner:,
      learning_item:,
      payment_transaction:,
      product:,
      subscription:
    )
  end
  # TODO: check moodle
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(nil)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(nil)
    allow_any_instance_of(MoodleRb::Client).to receive(:enrolments).and_return(double(create: nil))
    allow_any_instance_of(RiseUp::Client).to receive(:authenticate).and_return({ 'access_token' => 'random access token' })
    allow_any_instance_of(RiseUp::Client).to receive(:register_users_to_group).and_return(nil)
    allow_any_instance_of(RiseUp::Client).to receive(:create_session_group_subscription).and_return(RiseUp::ApiResource::SessionGroupSubscription.new(id: 'random_id'))
    allow_any_instance_of(RiseUp::Client).to receive(:create_training_subscription).and_return(RiseUp::ApiResource::TrainingSubscription.new(id: 'random_id'))
  end
end
