require 'rails_helper'
require 'spec_helper'

describe 'products/show.html.erb' do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_active_premium_plan,
      :with_shop,
      subdomain: 'test-0'
    )
  end
  let(:author) do
    create(
      :author,
      account: account
    )
  end
  let(:selectable_program) do
    create(
      :program,
      :with_future_start_date_sessions,
      :selectable,
      author: author,
      account: account
    )
  end

  let(:product) do
    create(
      :product,
      learning_item: selectable_program,
      account: account
    )
  end
  before do
    ActsAsTenant.current_tenant = account
    assign(
      :ticket,
      Ticket.new
    )
    assign(
      :product,
      product.decorate
    )
    render
  end

  context 'product published, with a program in session selectable mode' do
    let(:session_subscription_mode) { 'selectable' }
    it 'renders the session selectable cta' do
      expect(rendered).to have_css('#select-session-modal', count: 1)
    end
  end
end
