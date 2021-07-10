require 'rails_helper'
require 'spec_helper'
describe 'programs/show.html.erb' do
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
    assign(:callback_form_submission, CallbackFormSubmission.new)
    render
  end
  context 'program published and has a product and in session mode sliding' do
    let(:session_subscription_mode) { 'sliding' }
    it 'renders the program_buy_cta' do
      expect(rendered).to have_css('#buy-cta-mobile', count: 1)
    end
  end

  context 'program published, has a product and in session mode selectable' do
    let(:session_subscription_mode) { 'selectable'}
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
    let(:session_subscription_mode) { 'sliding'}
    it 'doesnt render the program_buy_cta' do
      expect(rendered).to match(/NA/)
    end
    context 'program has an upcoming session' do
      it 'renders the next session tag' do
        expect(rendered).to have_css('.next-session')
      end
    end
  end

  context 'program is upcoming status' do
    let(:program) do
      create(
        :program,
        :upcoming,
        :with_product,
        :with_future_start_date_sessions,
        upcoming_date: Date.new(1989, 12, 12),
        session_subscription_mode: session_subscription_mode,
        account: account
      ).decorate
    end
    let(:session_subscription_mode) { 'sliding'}
    context 'program has no upcoming date' do
      it 'should show the upcoming tag' do
        expect(rendered).to have_css('.upcoming-tag')
      end
    end
    context 'program has an upcoming date' do
      it 'should show the upcoming date' do
        expect(rendered).to have_selector('.upcoming-tag', text: l(Date.new(1989, 12, 12), format: '%d. %b %Y'))
      end
    end
    context 'program has a session in the future' do
      it 'should show the session start date'
    end
  end

  context 'program with courses_program' do
  end
end
