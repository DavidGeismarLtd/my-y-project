require 'rails_helper'
require 'spec_helper'

describe 'products/show.html.erb' do
  let(:account) do
    create(:account, :with_global_config)
  end
  let(:author) do
    create(
      :author,
      account:
    )
  end
  let(:program) do
    create(
      :program,
      :with_future_start_date_sessions,
      author:,
      account:
    )
  end
  let(:sessions_selection_mode) { 'display_sessions_with_future_end_date' }

  let(:product) do
    create(
      :product,
      stripe_checkout_mode:,
      sessions_selection_mode:,
      price_without_tax_cents: '12000',
      price_recurring_interval: 'month',
      learning_item: program,
      account:
    )
  end
  before do
    I18n.locale = :fr
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    assign(:ticket, Ticket.new)
    without_partial_double_verification do
      allow(view).to receive(:product).and_return(product.decorate)
    end
    render
  end
  context 'One Time payment' do
    let(:stripe_checkout_mode) { 'payment' }
    context 'product published display_sessions_with_future_end_date with a program' do
      let(:sessions_selection_mode) { 'display_sessions_with_future_end_date' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text('CHOISIR UNE SESSION')
      end
      it 'renders the righ price' do
        expect(rendered).to have_text('120')
      end
    end

    context 'product published automatic_earliest_start_date_with_future_end_date, with a program in automatic_earliest_start_date_with_future_end_date mode' do
      let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text('Acheter dès maintenant')
        expect(rendered).to have_text('Ajouter au panier')
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
      end
    end

    context 'product published, with a group' do
      let(:sessions_selection_mode) { nil }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text('Acheter dès maintenant')
        expect(rendered).to have_text('Ajouter au panier')
      end
      it 'renders the righ price' do
        expect(rendered).to have_text('120')
      end
    end
  end
  context 'Subscription' do
    let(:stripe_checkout_mode) { 'subscription' }
    context 'product published, with a program in session display_sessions_with_future_end_date mode' do
      let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
      it 'renders the session display_sessions_with_future_end_date cta' do
        expect(rendered).to have_text("S'abonner")
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
        expect(rendered).to have_text('/ mo.')
      end
    end

    context 'product published, with a program in automatic_earliest_start_date_with_future_end_date mode' do
      let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text("S'abonner")
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
        expect(rendered).to have_text('/ mo.')
      end
    end

    context 'product published, with a group' do
      let(:sessions_selection_mode) { nil }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text("S'abonner")
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
        expect(rendered).to have_text('/ mo.')
      end
    end
  end

  context 'Free product' do
    let(:stripe_checkout_mode) { 'free' }
    context 'product published, with a program in session display_sessions_with_future_end_date mode' do
      let(:sessions_selection_mode) { 'display_sessions_with_future_end_date' }
      it 'renders the session display_sessions_with_future_end_date cta' do
        expect(rendered).to have_text('CHOISIR UNE SESSION')
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('Gratuit')
      end
    end

    context 'product published, with a program in automatic_earliest_start_date_with_future_end_date mode' do
      let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }

      it 'renders the right ctas and text' do
        expect(rendered).to have_text("S'inscrire")
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('Gratuit')
      end
    end

    context 'product published, with a group' do
      let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text("S'inscrire")
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('Gratuit')
      end
    end
  end
end
