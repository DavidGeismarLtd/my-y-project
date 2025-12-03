require 'rails_helper'

RSpec.describe AccountCreationService do
  describe '.call' do
    let(:language) { 'en' }
    let(:theme) { nil }

    subject do
      AccountCreationService.call(
        subdomain: 'test',
        account_owner_email: 'test@gmail.com',
        default_language_code: language,
        default_currency_code: 'EUR',
        lms_type: 'three_sixty_learning',
        enterprise_features:,
        with_stripe_account: false,
        theme:,
        self_register: false
      )
    end

    before do
      create(:currency, code: 'EUR')
      create(:language, code: language)
      create(:app_option, name: 'enterprise')
      allow(Stripe::Account).to receive(:create).and_return({ id: 'test' })
      subject
    end
    context 'basic account' do
      let(:enterprise_features) { false }
      it 'should create a basic account with the right data' do
        expect(Account.first.subdomain).to eq('test')
        expect(Account.first.domain).to eq('lvh.me')
        expect(Account.first.email).to eq('test@gmail.com')
        expect(Account.first.name).to eq('test')
        expect(Account.first.human_name).to eq('test')
        expect(Account.first.lms_type).to eq('three_sixty_learning')
      end

      it 'should create an account owner' do
        expect(AccountOwner.first.email).to eq('test@gmail.com')
        expect(AccountOwner.first.account_id).to eq(Account.first.id)
      end

      it 'should create a global config' do
        expect(GlobalConfig.first.stripe_account).to eq({ 'id' => 'test' })
        expect(GlobalConfig.first.stripe_account_link).to eq(nil)
      end

      it 'should create a default currency' do
        expect(AccountsCurrency.first.account_id).to eq(Account.first.id)
        expect(AccountsCurrency.first.currency_id).to eq(Currency.find_by(code: 'EUR').id)
        expect(AccountsCurrency.first.default).to eq(true)
      end

      it 'should create a default language in en' do
        expect(AccountsLanguage.first.account_id).to eq(Account.first.id)
        expect(AccountsLanguage.first.language_id).to eq(Language.find_by(code: 'en').id)
      end

      it 'should create an app style' do
        expect(AppStyle.first.account_id).to eq(Account.first.id)
      end

      it 'should create pages for the website' do
        expect(Page.where(account_id: Account.first.id).count).to eq(10)
      end

      it 'should create fields for the website' do
        expect(EditableField.where(account_id: Account.first.id).count).to eq(23)
      end

      it 'account should have a status of deployed' do
        expect(Account.first.status).to eq('deployed')
      end

      it 'should invite the account owner' do
        expect(AccountOwner.first.invitation_token).to_not eq(nil)
      end

      context 'Given we want a Maglev site along with a Yunoo account' do
        let(:theme) { 'classic' }

        it 'should create a Maglev site' do
          expect(Account.first.maglev_site.name).to eq "test's site"
          expect(Maglev::Page.pluck(:title_translations)).to eq([{"en"=>"Home"},
                                                                  {"en"=>"Contact Us"},
                                                                  {"en"=>"Select an account"},
                                                                  {"en"=>"New Organization"},
                                                                  {"en"=>"Authors"},
                                                                  {"en"=>"Privacy Policy"},
                                                                  {"en"=>"Terms and Conditions"}])
        end

        context 'Given the locale is FR' do
          let(:language) { 'fr' }

          it 'should create a Maglev site' do
            expect(Account.first.maglev_site.name).to eq "test's site"
            expect(Maglev::Page.pluck(:title_translations)).to eq([{"fr"=>"Accueil"},
                                                                  {"fr"=>"Nous contacter"},
                                                                  {"fr"=>"Auteurs"},
                                                                  {"fr"=>"Sélectionner un compte"},
                                                                  {"fr"=>"Nouvelle organisation"},
                                                                  {"fr"=>"Politique de confidentialité"},
                                                                  {"fr"=>"Conditions générales"}])
          end
        end
      end
    end

    context 'with enterprise features' do
      let(:enterprise_features) { true }

      it 'should create an account with enterprise features' do
        expect(Account.first.app_options_subscriptions.first.app_option.name).to eq('enterprise')
      end
    end
  end
end
