# require 'rails_helper'
#
# RSpec.describe StripeWebhooks::EventsController, type: :request do
#   before { ActsAsTenant.current_tenant = account }
#   #   let(:stripe_event) do
#   #     {
#   #       id: 'evt_1KcnpcKKjaxwtHS62hN7OOJp',
#   #       object: 'event',
#   #       account: 'acct_1IsyEcKKjaxwtHS6',
#   #       api_version: '2020-08-27',
#   #       created: 1_647_164_120,
#   #       data: {
#   #         object: {
#   #           id: 'cs_test_b1J5LX6N8Kw4LjzcbHLz1AP3jbhqFJwhOgBdAMSFlsH9kgUNTktCEiPc8d',
#   #           object: 'checkout.session',
#   #           after_expiration: nil,
#   #           allow_promotion_codes: true,
#   #           amount_subtotal: 1000,
#   #           amount_total: 1300,
#   #           automatic_tax: {
#   #             enabled: false,
#   #             status: nil
#   #           },
#   #           billing_address_collection: 'required',
#   #           cancel_url: 'http://demo.lvh.me:3000/en/cart',
#   #           client_reference_id: nil,
#   #           consent: nil,
#   #           consent_collection: nil,
#   #           currency: 'eur',
#   #           customer: 'cus_LJQe1MxZlUGAkK',
#   #           customer_creation: nil,
#   #           customer_details: {
#   #             email: 'dageismar+testlmsresp@gmail.com',
#   #             phone: nil,
#   #             tax_exempt: 'none',
#   #             tax_ids: []
#   #           },
#   #           customer_email: nil,
#   #           expires_at: 1_647_250_505,
#   #           livemode: false,
#   #           locale: 'en',
#   #           metadata: {
#   #             user_locale: 'en',
#   #             shop_id: account.shop.id,
#   #             user_id: customer.id,
#   #             account_id: account.id,
#   #             product_ids: product.id,
#   #             session_ids: session_ids
#   #           },
#   #           mode: 'payment',
#   #           payment_intent: 'pi_3KcnpOKKjaxwtHS61iX8IuQF',
#   #           payment_link: nil,
#   #           payment_method_options: {
#   #           },
#   #           payment_method_types: %w[
#   #             card
#   #             sepa_debit
#   #           ],
#   #           payment_status: 'paid',
#   #           phone_number_collection: {
#   #             enabled: false
#   #           },
#   #           recovered_from: nil,
#   #           setup_intent: nil,
#   #           shipping: nil,
#   #           shipping_address_collection: nil,
#   #           shipping_options: [],
#   #           shipping_rate: nil,
#   #           status: 'complete',
#   #           submit_type: 'pay',
#   #           subscription: nil,
#   #           success_url: 'http://demo.lvh.me:3000/en/thank-you?checkout_session_id={CHECKOUT_SESSION_ID}',
#   #           tax_id_collection: {
#   #             enabled: true
#   #           },
#   #           total_details: {
#   #             amount_discount: 0,
#   #             amount_shipping: 0,
#   #             amount_tax: 300
#   #           },
#   #           url: nil
#   #         }
#   #       },
#   #       livemode: false,
#   #       pending_webhooks: 1,
#   #       request: {
#   #         id: nil,
#   #         idempotency_key: nil
#   #       },
#   #       type: 'checkout.session.completed'
#   #     }
#   #   end
#   let!(:account) do
#     create(
#       :account,
#       :with_active_premium_plan,
#       :with_global_config,
#       :with_app_style,
#       :with_shop,
#       subdomain: 'app'
#     )
#   end
#
#   let(:program) do
#     create(
#       :program,
#       account: account
#     )
#   end
#   let!(:product) do
#     create(
#       :product,
#       :published,
#       learning_item: program,
#       account: account,
#       yunoo_title_en: 'English name',
#       yunoo_title_fr: 'French name'
#     )
#   end
#
#   before do
#     create_page('all', account)
#     create_page('catalogue', account)
#   end
#
#   describe 'it posts a successfull checkout to stripe events' do
#     it 'renders the programs' do
#       post "http://app.lvh.me:3000/stripe_events"
#
#       expect(response.body).to include(product.yunoo_title)
#     end
#   end
#   describe 'it posts a cancel subscription event to stripe events' do
#     it 'renders the programs' do
#       post "http://app.lvh.me:3000/stripe_events"
#
#       expect(response.body).to include(product.yunoo_title)
#     end
#   end
# end
