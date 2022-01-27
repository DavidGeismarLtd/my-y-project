require 'rails_helper'
require 'spec_helper'

describe 'programs/show.html.erb' do
  let!(:global_config) do
    create(
      :global_config,
      default_locale: :en,
      account: account
    )
  end

  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_shop,
      global_config: global_config,
      subdomain: 'app'
    )
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end

  let(:program) do
    create(
      :program,
      :published,
      :with_product,
      :with_future_start_date_sessions,
      session_subscription_mode: session_subscription_mode,
      account: account
    ).decorate
  end
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_shop,
      subdomain: 'test-0'
    )
  end
  before do
    assign(
      :program,
      program
    )
    assign(
      :ticket,
      Ticket.new
    )
    render
  end
  context 'program published and has a product and in session mode sliding' do
    let(:session_subscription_mode) { 'sliding' }
    it 'renders the program_buy_cta' do
      expect(rendered).to have_css('#buy-cta-mobile', count: 1)
    end
  end

  context 'program published, has a product and in session mode selectable' do
    let(:session_subscription_mode) { 'selectable' }
    it 'renders the session selectable cta' do
      expect(rendered).to have_css('#select-session-modal', count: 1)
    end
  end

  context 'program published and has no product' do
    let(:program) do
      create(
        :program,
        :published,
        :with_future_start_date_sessions,
        session_subscription_mode: session_subscription_mode,
        account: account
      ).decorate
    end
    let(:session_subscription_mode) { 'sliding' }
    it 'doesnt render the program_buy_cta' do
      expect(rendered).to match(/NA/)
    end
    context 'program has an upcoming session' do
      it 'renders the next session tag' do
        expect(rendered).to have_css('.next-session')
      end
    end
  end
end
