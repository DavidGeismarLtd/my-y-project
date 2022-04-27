# require 'rails_helper'
#
# RSpec.describe 'Direct Buy a program', type: :feature, js: true do
#   before { ActsAsTenant.current_tenant = account }
#   let(:account) do
#     create(
#       :account,
#       :with_active_premium_plan,
#       :with_global_config,
#       :with_shop,
#       subdomain: 'test-product'
#     )
#   end
#
#   let!(:product_page) do
#     create(
#       :page,
#       account: account,
#       name: 'product'
#     )
#   end
#   let!(:app_style) do
#     create(
#       :app_style,
#       account: account
#     )
#   end
#   let(:customer) do
#     create(:user, :customer, account: account)
#   end
#   let(:product) do
#     create(
#       :product,
#       :published,
#       stripe_price_id: stripe_price_id,
#       stripe_product_id: stripe_product_id,
#       stripe_checkout_mode: stripe_checkout_mode,
#       learning_item: learning_item,
#       account: account
#     )
#   end
#
#   let(:stripe_event) do
#     {
#       id: 'evt_1KcnpcKKjaxwtHS62hN7OOJp',
#       object: 'event',
#       account: 'acct_1IsyEcKKjaxwtHS6',
#       api_version: '2020-08-27',
#       created: 1_647_164_120,
#       data: {
#         object: {
#           id: 'cs_test_b1J5LX6N8Kw4LjzcbHLz1AP3jbhqFJwhOgBdAMSFlsH9kgUNTktCEiPc8d',
#           object: 'checkout.session',
#           after_expiration: nil,
#           allow_promotion_codes: true,
#           amount_subtotal: 1000,
#           amount_total: 1300,
#           automatic_tax: {
#             enabled: false,
#             status: nil
#           },
#           billing_address_collection: 'required',
#           cancel_url: 'http://demo.lvh.me:3000/en/cart',
#           client_reference_id: nil,
#           consent: nil,
#           consent_collection: nil,
#           currency: 'eur',
#           customer: 'cus_LJQe1MxZlUGAkK',
#           customer_creation: nil,
#           customer_details: {
#             email: 'dageismar+testlmsresp@gmail.com',
#             phone: nil,
#             tax_exempt: 'none',
#             tax_ids: []
#           },
#           customer_email: nil,
#           expires_at: 1_647_250_505,
#           livemode: false,
#           locale: 'en',
#           metadata: {
#             user_locale: 'en',
#             shop_id: account.shop.id,
#             user_id: customer.id,
#             account_id: account.id,
#             product_ids: product.id,
#             session_ids: session_ids
#           },
#           mode: 'payment',
#           payment_intent: 'pi_3KcnpOKKjaxwtHS61iX8IuQF',
#           payment_link: nil,
#           payment_method_options: {
#           },
#           payment_method_types: %w[
#             card
#             sepa_debit
#           ],
#           payment_status: 'paid',
#           phone_number_collection: {
#             enabled: false
#           },
#           recovered_from: nil,
#           setup_intent: nil,
#           shipping: nil,
#           shipping_address_collection: nil,
#           shipping_options: [],
#           shipping_rate: nil,
#           status: 'complete',
#           submit_type: 'pay',
#           subscription: nil,
#           success_url: 'http://demo.lvh.me:3000/en/thank-you?checkout_session_id={CHECKOUT_SESSION_ID}',
#           tax_id_collection: {
#             enabled: true
#           },
#           total_details: {
#             amount_discount: 0,
#             amount_shipping: 0,
#             amount_tax: 300
#           },
#           url: nil
#         }
#       },
#       livemode: false,
#       pending_webhooks: 1,
#       request: {
#         id: nil,
#         idempotency_key: nil
#       },
#       type: 'checkout.session.completed'
#     }
#   end
#
#   before do
#     create_page('all', account)
#     ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
#     Capybara.app_host = 'http://test-product.lvh.me'
#     allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
#   end
#
#   context 'one time payment product' do
#     let(:stripe_price_id) { 'price_1Kc3CxKKjaxwtHS6XdvoUA6I' }
#     let(:stripe_product_id) { 'prod_LIeVTT4atvw4xN' }
#     let(:stripe_checkout_mode) { 'payment' }
#     let(:session_ids) { nil }
#     context 'when learning item is a program' do
#       let(:learning_item) { create(:program, :with_future_start_date_sessions, account: account) }
#       context 'When a signed in user is buying a product' do
#         before do
#           sign_in customer
#           visit product_path(subdomain: 'test-product', id: product.id)
#           find('#buy-cta-desktop').click
#         end
#
#         it 'ends up on the stripe checkout page for the one time payment product' do
#           expect(current_url).to match('checkout')
#           expect(page).to have_content('Connexion')
#           binding.pry
#         end
#
#         # it 'simulates the redirection' do
#         #   pending
#         #   allow_any_instance_of(StripeWebhooks::EventsController).to receive(:verify_signature).and_return(nil)
#         #   VCR.turned_off do
#         #     response = HTTParty.post(
#         #       "#{Capybara.app_host}/stripe_webhooks/events",
#         #       data: stripe_event
#         #     )
#         #   end
#
#           # post on events EventsController with payload
#           # redirects to thank_you page
#           # redirect_to
#         # end
#       end
#     end
#     context 'when learning item is a group' do
#       let(:learning_item) { create(:group, account: account) }
#       context 'When a signed in user is buying a product' do
#         before do
#           sign_in customer
#           visit product_path(subdomain: 'test-product', id: product.id)
#           find('#buy-cta-desktop').click
#         end
#
#         it 'ends up on the stripe checkout page for the one time payment product' do
#           expect(current_url).to match('checkout')
#           expect(page).to have_content('Connexion')
#           binding.pry
#         end
#
#         # it 'simulates the redirection' do
#         #   pending
#         #   allow_any_instance_of(StripeWebhooks::EventsController).to receive(:verify_signature).and_return(nil)
#         #   VCR.turned_off do
#         #     response = HTTParty.post(
#         #       "#{Capybara.app_host}/stripe_webhooks/events",
#         #       data: stripe_event
#         #     )
#         #   end
#
#           # post on events EventsController with payload
#           # redirects to thank_you page
#           # redirect_to
#         # end
#       end
#     end
#   end
#
#   context 'subscription product' do
#     let(:stripe_price_id) { 'price_1Kc3CxKKjaxwtHS6XdvoUA6I' }
#     let(:stripe_product_id) { 'prod_LIeVTT4atvw4xN' }
#     let(:stripe_checkout_mode) { 'subscription' }
#     let(:learning_item) { create(:program, :with_future_start_date_sessions, account: account) }
#     let(:session_ids) { nil }
#     context 'When the signed in user is buying a product' do
#       before do
#         sign_in customer
#         visit product_path(subdomain: 'test-product', id: product.id)
#         find('#buy-cta-desktop').click
#       end
#
#       it 'ends up on the stripe checkout page for the one time payment product' do
#         expect(current_url).to match('checkout')
#         expect(page).to have_content('Connexion')
#       end
#
#       it 'simulates the redirection' do
#         pending
#         allow_any_instance_of(StripeWebhooks::EventsController).to receive(:verify_signature).and_return(nil)
#         VCR.turned_off do
#           response = HTTParty.post(
#             "#{Capybara.app_host}/stripe_webhooks/events",
#             data: stripe_event
#           )
#         end
#
#         # post on events EventsController with payload
#         # redirects to thank_you page
#         # redirect_to
#       end
#     end
#   end
#
#   # context 'When the user is signed in' do
#   #   let(:user) { create(:user, account: account) }
#   #   context 'on product page' do
#   #     it 'does not ask for sign up' do
#   #       visit user_session_path(subdomain: 'test-program')
#   #       sign_in user
#   #       visit program_path(subdomain: 'test-program', id: program.id)
#   #       find('#buy-cta-desktop').click
#   #       fill_stripe_checkout
#   #     end
#   #   end
#   # end
#
#   #   context 'When the user is signed out' do
#   #     let!(:user) do
#   #       create(
#   #         :user,
#   #         account: account,
#   #         password: 'this is secret',
#   #         password_confirmation: 'this is secret'
#   #       )
#   #     end
#   #     context 'on product page' do
#   #       it 'ask for sign up' do
#   #         visit program_path(subdomain: 'test-program', id: program.id)
#   #         find('#buy-cta-desktop').click
#   #         within 'div#devise-links' do
#   #           click_on I18n.t('views.devise.shared.links.login')
#   #         end
#   #         expect(page).to have_content('Connexion')
#   #         fill_in(I18n.t('views.devise.sessions.new.email'), with: user.email)
#   #         fill_in(I18n.t('views.devise.sessions.new.password'), with: 'this is secret')
#   #         click_button(I18n.t('views.devise.shared.links.login'))
#   #         fill_stripe_checkout
#   #       end
#   #     end
#   #   end
#   # end
#
#   # context 'unique program' do
#   #   let(:session_subscription_mode) { 'unique' }
#   #   context 'When the user is not signed up' do
#   #     context 'on product page' do
#   #       it 'opens the stripe checkout' do
#   #         allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
#   #         visit program_path(id: program.id)
#   #         find('#buy-cta-desktop').click
#   #         fill_signup
#   #         fill_stripe_checkout
#   #       end
#   #     end
#   #   end
#
#   #   context 'When the user is signed in' do
#   #     let(:user) { create(:user, account: account) }
#   #     context 'on product page' do
#   #       it 'does not ask for sign up' do
#   #         visit user_session_path(subdomain: 'test-program')
#   #         sign_in user
#   #         visit program_path(subdomain: 'test-program', id: program.id)
#   #         find('#buy-cta-desktop').click
#   #         fill_stripe_checkout
#   #       end
#   #     end
#   #   end
#
#   #   context 'When the user is signed out' do
#   #     let!(:user) do
#   #       create(
#   #         :user,
#   #         account: account,
#   #         password: 'this is secret',
#   #         password_confirmation: 'this is secret'
#   #       )
#   #     end
#   #     context 'on product page' do
#   #       it 'ask for sign up' do
#   #         visit program_path(subdomain: 'test-program', id: program.id)
#   #         find('#buy-cta-desktop').click
#   #         within 'div#devise-links' do
#   #           click_on 'Se connecter'
#   #         end
#   #         expect(page).to have_content('Connexion')
#   #         fill_in('Email', with: user.email)
#   #         fill_in('Mot de passe', with: 'this is secret')
#   #         click_button('Se connecter')
#   #         fill_stripe_checkout
#   #       end
#   #     end
#   #   end
#   # end
#
#   # context 'selectable program' do
#   #   let(:session_subscription_mode) { 'selectable' }
#   # context 'When the user is not signed up' do
#   #   context 'on product page' do
#   #     it 'it asks the user to signup before opening the stripe checkout' do
#   #       visit program_path(id: program.id)
#   #       find('.select-session-open').click
#   #       find('#select-session-submit-buy-now').click
#   #       fill_signup
#   #       fill_stripe_checkout
#   #     end
#   #   end
#   # end
#   #
#   # context 'When the user is signed in' do
#   #   let(:user) { create(:user, account: account) }
#   #   context 'on product page' do
#   #     it 'does not ask for sign up and opens the stripe checkout' do
#   #       pending('fix')
#   #       sign_in user
#   #       visit program_path(subdomain: 'test-program', id: program.id)
#   #       find('.select-session-open').click
#   #       find('#select-session-submit-buy-now').click
#   #       # fill_stripe_checkout
#   #       # sign_out user
#   #     end
#   #   end
#   # end
#
#   # context 'When the user is signed out' do
#   #   let!(:user) do
#   #     create(
#   #       :user,
#   #       account: account,
#   #       password: 'this is secret',
#   #       password_confirmation: 'this is secret'
#   #     )
#   #   end
#   #   context 'on product page' do
#   #     it 'ask for sign up' do
#   #       visit program_path(subdomain: 'test-program', id: program.id)
#   #       find('.select-session-open').click
#   #       within 'div#devise-links' do
#   #         click_on 'Se connecter'
#   #       end
#   #       expect(page).to have_content('Connexion')
#   #       fill_in('Email', with: user.email)
#   #       fill_in('Mot de passe', with: 'this is secret')
#   #       click_button('Se connecter')
#   #       fill_stripe_checkout
#   #     end
#   #   end
#   # end
#   # end
#
#   def fill_signup
#     fill_in(I18n.t('views.devise.registrations.new.first_name'), with: 'Elon')
#     fill_in(I18n.t('views.devise.registrations.new.last_name'), with: 'Musk')
#     fill_in(I18n.t('views.devise.registrations.new.email'), with: 'elon@tesla.com')
#     fill_in(I18n.t('views.devise.registrations.new.password'), with: 'spaceXrocks')
#     fill_in(I18n.t('views.devise.registrations.new.password_confirmation'), with: 'spaceXrocks')
#     click_button I18n.t('views.devise.registrations.new.create_account')
#   end
#
#   def fill_stripe_checkout
#     sleep 5
#     fill_in('cardNumber', with: '4242424242424242')
#     fill_in('cardExpiry', with: '1234')
#     fill_in('cardCvc', with: '456')
#     fill_in('billingName', with: 'Elon Musk')
#     fill_in('billingAddressLine1', with: '1 downing street')
#     fill_in('City', with: 'London')
#     fill_in('billingPostalCode', with: 'W69LH')
#     click_button 'Pay'
#   end
# end
