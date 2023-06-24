# require 'rails_helper'
# rethink this test
# RSpec.describe DemoAccountCreationService do
#   describe '.call' do
#     subject do
#       described_class.call(
#         subdomain: 'test',
#         account_owner_email: 'test@gmail.com',
#         default_language: 'en',
#         default_currency: 'EUR',
#         lms_type: 'three_sixty_learning',
#         enterprise_features:,
#         with_stripe_account: false
#       )
#     end

#     before do
#       create(:currency, code: 'EUR')
#       create(:language, code: 'en')
#       create(:app_option, name: 'enterprise')
#       allow(Stripe::Account).to receive(:create).and_return({ id: 'test' })
#       subject
#     end
#     context 'basic account' do
#       let(:enterprise_features) { false }
#       it 'should create a basic account with the right data' do
#         expect(Account.first.subdomain).to eq('test')
#         expect(Account.first.domain).to eq('lvh.me')
#         expect(Account.first.email).to eq('test@gmail.com')
#         expect(Account.first.name).to eq('test')
#         expect(Account.first.human_name).to eq('test')
#         expect(Account.first.lms_type).to eq('three_sixty_learning')
#       end

#       it 'should create an account owner' do
#         expect(AccountOwner.first.email).to eq('test@gmail.com')
#         expect(AccountOwner.first.account_id).to eq(Account.first.id)
#       end

#       it 'should create a global config setup for test' do
#         expect(GlobalConfig.first.stripe_account).not_to be_nil
#         expect(GlobalConfig.first.three_sixty_learning_company_id).not_to be_nil
#         expect(GlobalConfig.first.three_sixty_learning_api_key).not_to be_nil
#         expect(GlobalConfig.first.three_sixty_learning_sso_secret).not_to be_nil
#         expect(GlobalConfig.first.moodle_api_key).not_to be_nil
#         expect(GlobalConfig.first.moodle_lms_base_url).not_to be_nil
#         expect(GlobalConfig.first.three_sixty_learning_base_url).not_to be_nil
#         expect(GlobalConfig.first.rise_up_sso_secret).not_to be_nil
#         expect(GlobalConfig.first.rise_up_base_url).not_to be_nil
#         expect(GlobalConfig.first.rise_up_private_api_key).not_to be_nil
#         expect(GlobalConfig.first.rise_up_public_api_key).not_to be_nil
#       end

#       it 'should create a default currency' do
#         expect(AccountsCurrency.first.account_id).to eq(Account.first.id)
#         expect(AccountsCurrency.first.currency_id).to eq(Currency.find_by(code: 'EUR').id)
#         expect(AccountsCurrency.first.default).to eq(true)
#       end

#       it 'should create a default language in en' do
#         expect(AccountsLanguage.first.account_id).to eq(Account.first.id)
#         expect(AccountsLanguage.first.language_id).to eq(Language.find_by(code: 'en').id)
#       end

#       it 'should create an app style' do
#         expect(AppStyle.first.account_id).to eq(Account.first.id)
#       end

#       it 'should create billing details' do
#         expect(BillingDetail.first.account_id).to eq(Account.first.id)
#       end

#       it 'should create pages for the website' do
#         expect(Page.where(account_id: Account.first.id).count).to eq(10)
#       end

#       it 'should create fields for the website' do
#         expect(EditableField.where(account_id: Account.first.id).count).to eq(24)
#       end

#       it 'account should have a status of deployed' do
#         expect(Account.first.status).to eq('deployed')
#       end

#       it 'should invite the account owner' do
#         expect(AccountOwner.first.invitation_token).to_not eq(nil)
#       end

#       it 'should seed the account with one billing detail' do
#         expect(BillingDetail.count).to eq(1)
#       end
#       it 'should seed the account with one manager' do
#         expect(Manager.count).to eq(1)
#       end

#       it 'should seed the account with some LMS specific data' do
#         expect(ThreeSixtyLearning::Program.count).to be > 3
#         expect(ThreeSixtyLearning::Course.count).to be > 3
#         expect(ThreeSixtyLearning::Path).to be > 3
#         expect(ThreeSixtyLearning::Session).to be > 3
#         expect(ThreeSixtyLearning::PathSession).to be > 3
#         expect(ThreeSixtyLearning::Skill).to be > 3
#       end
#     end

#     context 'with enterprise features' do
#       let(:enterprise_features) { true }

#       it 'should create an account with enterprise features' do
#         expect(Account.first.app_options_subscriptions.first.app_option.name).to eq('enterprise')
#       end
#     end
#   end
# end
