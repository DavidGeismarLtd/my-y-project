require 'rails_helper'

RSpec.describe InvoiceCreationService do
  describe '.perform' do
    let(:account) do
      create(
        :account,
        :with_shop,
        :with_global_config
      )
    end

    let(:billing_detail) do
      create(
        :billing_detail,
        account: account,
        current_increment: current_increment,
        send_invoice_after_checkout: true,
        company_name: 'Ma petite entreprise',
        line_1_address: '10 rue du bac',
        line_2_address: 'rue du bac',
        city: 'Paris',
        postal_code: '75100',
        country: 'FR',
        email: 'monentreprise@gmail.com',
        company_number: 'company_num',
        tax_number: '123456789',
        invoice_prefix: nil
      )
    end

    let(:checkout_session) do
      {
        'id' => 'cs_test_a1wiHPl2zeYC9tfa9Ks9bkfTUSPG3oPehy8CBap740Rph76N5n0S9W8tK1',
        'url' => nil,
        'mode' => 'payment',
        'locale' => 'fr',
        'object' => 'checkout.session',
        'currency' => 'eur',
        'customer' => 'cus_Jq4ukyJ9DxFYDe',
        'livemode' => false,
        'metadata' => {
          'shop_id' => '3',
          'user_id' => '73',
          'product_ids' => '60',
          'session_ids' => '155'
        },
        'shipping' => nil,
        'cancel_url' => 'http://demo.yunoo.io/cart',
        'submit_type' => 'pay',
        'success_url' => 'http://demo.yunoo.io/thank-you',
        'amount_total' => 49_900,
        'setup_intent' => nil,
        'subscription' => nil,
        'automatic_tax' => {
          'status' => nil,
          'enabled' => false
        },
        'total_details' => {
          'amount_tax' => 0,
          'amount_discount' => 0,
          'amount_shipping' => 0
        },
        'customer_email' => 'davidgeismar+testyunoo903@yunoo.io',
        'payment_intent' => 'pi_1JCOkxCqegLAVRui98raogPq',
        'payment_status' => 'paid',
        'amount_subtotal' => 49_900,
        'customer_details' => {
          'email' => 'davidgeismar+testyunoo903@yunoo.io',
          'tax_ids' => [],
          'tax_exempt' => 'none'
        },
        'client_reference_id' => nil,
        'payment_method_types' => ['card'],
        'allow_promotion_codes' => nil,
        'payment_method_options' => {},
        'billing_address_collection' => nil,
        'shipping_address_collection' => nil
      }
    end

    let(:user) do
      create(
        :user,
        account: account
      )
    end

    let(:stripe_event) do
      create(
        :stripe_event,
        account: account
      )
    end

    let(:payment_transaction) do
      create(
        :payment_transaction,
        account: account,
        shop: account.shop,
        user: user,
        stripe_event: stripe_event,
        stripe_checkout_session: checkout_session
      )
    end

    let(:line_items) do
      [
        OpenStruct.new({
                         id: 'li_1JvCWXCqegLAVRuiccGOPQak',
                         object: 'item',
                         amount_subtotal: 4900,
                         amount_total: 4900,
                         currency: 'eur',
                         description: 'Session - 02/09/2021 - 31/12/2021 - Developpement  Apprenez à programmer avec JavaScript',
                         price: {
                           id: 'price_1JvCWXCqegLAVRuicg3FvOHi',
                           object: 'price',
                           active: false,
                           billing_scheme: 'per_unit',
                           created: 1_636_772_605,
                           currency: 'eur',
                           livemode: false,
                           lookup_key: nil,
                           metadata: {},
                           nickname: nil,
                           product: 'prod_KaNHcwiBNxJtWO',
                           recurring: nil,
                           tax_behavior: 'unspecified',
                           tiers_mode: nil,
                           transform_quantity: nil,
                           type: 'one_time',
                           unit_amount: 4900,
                           unit_amount_decimal: '4900'
                         },
                         quantity: 1
                       })
      ]
    end

    let(:stripe_customer) do
      OpenStruct.new(
        {
          id: 'cus_Jq4ukyJ9DxFYDe',
          object: 'customer',
          address: OpenStruct.new({
                                    city: 'Londres',
                                    country: 'UK',
                                    line1: '73 Brunswick House',
                                    line2: 'Parrs way',
                                    postal_code: 'W69LH',
                                    state: nil
                                  }),
          balance: 0,
          created: 1_626_094_875,
          currency: nil,
          default_source: nil,
          delinquent: false,
          description: nil,
          discount: nil,
          email: 'client@gmail.com',
          invoice_prefix: '0DF30297',
          invoice_settings: {
            custom_fields: nil,
            default_payment_method: nil,
            footer: nil
          },
          livemode: false,
          metadata: {},
          name: 'Jean Client',
          phone: nil,
          preferred_locales: [],
          shipping: nil,
          tax_exempt: 'none'
        }
      )
    end

    subject do
      allow(Stripe::Checkout::Session).to receive(:list_line_items).and_return(line_items)
      allow(Stripe::Customer).to receive(:retrieve).and_return(stripe_customer)
      InvoiceCreationService.new(
        account.global_config.stripe_account['id'],
        payment_transaction.id
      )
    end
    context 'client is a company' do
      pending
      # invoice should have company data such as tax_number
    end
    context 'client is not a company' do
      let(:current_increment) { 0 }
      it 'create a new invoice with correct data' do
        billing_detail
        subject.perform
        invoice = Invoice.last
        expect(invoice.account).to eq(account)
        expect(invoice.number).to eq('1')
        expect(invoice.from_company_name).to eq('Ma petite entreprise')
        expect(invoice.from_line_1).to eq('10 rue du bac')
        expect(invoice.from_line_2).to eq('rue du bac')
        expect(invoice.from_city).to eq('Paris')
        expect(invoice.from_postal_code).to eq('75100')
        expect(invoice.from_country).to eq('FR')
        expect(invoice.from_email).to eq('monentreprise@gmail.com')
        expect(invoice.from_tax_number).to eq('123456789')
        expect(invoice.from_company_number).to eq('company_num')
        expect(invoice.to_email).to eq('client@gmail.com')
        expect(invoice.to_full_name).to eq('Jean Client')
        expect(invoice.to_city).to eq('Londres')
        expect(invoice.to_country).to eq('UK')
        expect(invoice.to_line_1).to eq('73 Brunswick House')
        expect(invoice.to_line_2).to eq('Parrs way')
        expect(invoice.to_postal_code).to eq('W69LH')
        expect(invoice.to_tax_number).to eq(nil)
        expect(invoice.amount_subtotal_cents).to eq(49_900)
        expect(invoice.amount_total_cents).to eq(49_900)
        expect(invoice.amount_tax_cents).to eq(0)
        expect(invoice.currency).to eq('eur')
      end
      context 'with set current_increment' do
        let(:current_increment) { 5 }
        it 'updates billing details current_increment' do
          billing_detail
          subject.perform
          expect(billing_detail.reload.current_increment).to eq(6)
        end
      end

      it 'creates correct invoice items' do
        billing_detail
        subject.perform
        invoice_item = Invoice.last.invoice_items.first
        expect(invoice_item.description).to eq('Session - 02/09/2021 - 31/12/2021 - Developpement  Apprenez à programmer avec JavaScript')
        expect(invoice_item.amount_subtotal_cents).to eq(4900)
        expect(invoice_item.currency).to eq('eur')
        expect(invoice_item.quantity).to eq(1)
        expect(invoice_item.vat_rate).to eq(nil)
      end
    end
  end
end
