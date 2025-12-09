require 'rails_helper'
RSpec.shared_context 'direct_buy_context', shared_context: :metadata do
  # On Stripe test environment, create a product with a 20€ price without taxes.
  # Product should have "Formation 1" as title.
  # Product should have "Mon parcours de formation programmation" as description.
  let(:stripe_price_id) { ENV['STRIPE_TEST_PRICE_ID'] }
  let(:stripe_product_id) { ENV['STRIPE_TEST_PRODUCT_ID'] }
  let(:acquisition_mode) { 'payment' }
  let(:price_recurring_interval) { 'month' }
  let(:sessions_selection_mode) { nil }
  let(:product) do
    create(
      :product,
      :published,
      sessions_selection_mode:,
      stripe_test_price_id: stripe_price_id,
      payment_mode: 'test',
      stripe_test_product_id: stripe_product_id,
      yunoo_title: 'Formation 1',
      default_price_without_tax_cents: 2000,
      display_price_kind: 'price_without_tax',
      allow_online_payment: true,
      acquisition_mode:,
      price_recurring_interval:,
      learning_item:,
      account:
    )
  end

  def run_one_time_payment_expectations
    expect(page).to have_current_path(/checkout/, url: true, wait: 10)
    expect(page).to have_content('20,00 €')
    expect(page).to have_content('Mon parcours de formation programmation')
  end

  def run_subscription_expectation
    expect(page).to have_current_path(/checkout/, url: true, wait: 10)
    expect(page).to have_content('0,99 €')
    expect(page).to have_content('Facturé tous les mois')
    expect(page).to have_content('Abonnement Formations Gold')
  end

  before do
    visit "http://subdomain.lvh.me/fr/products/#{product.slug}"
  end
end
