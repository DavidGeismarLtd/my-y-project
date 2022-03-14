require 'rails_helper'

RSpec.describe DatalayerSupport, type: :controller do

  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program'
    )
  end

  let(:informatique_skill) do
    create(:skill, name: 'informatique')
  end

  let(:java_skill) do
    create(:skill, name: 'java')
  end

  let(:social_skill) do
    create(:skill, name: 'social')
  end

  let(:program) do
    create(:program, account: account, yunoo_title: 'new program')
  end

  let!(:program_skills) do
    [
      create(
        :program_skill,
        program: program,
        skill: informatique_skill,
        visible: true
      ),
      create(
        :program_skill,
        program: program,
        skill: java_skill,
        visible: true
      ),
      create(
        :program_skill,
        program: program,
        skill: social_skill,
        visible: false
      )
    ]
  end

  let(:product) do
    create(:product, item: program, account: account, price_cents: 2000)
  end

  let(:controller_name) { 'fake' }
  let(:action_name) { 'test' }

  controller(ApplicationController) do
    # module included dynamicaly below
  end

  let(:controller_class) { controller.class }

  before do
    allow(controller_class).to receive(:controller_name).and_return(controller_name)
    controller_class.send(:include, described_class)

    allow(controller).to receive(:controller_name).and_return(controller_name)
    allow(controller).to receive(:action_name).and_return(action_name)
  end

  describe '#datalayer_actions_payload' do

    context 'programs controller' do
      let(:controller_name) { 'programs' }

      context 'show action' do
        let(:action_name) { 'show' }

        it 'returns the correct payload' do
          expect(
            controller.datalayer_actions_payload
          ).to eq({
                    event: 'view_item',
                    items: [{
                      item_id: product.id,
                      item_name: 'new program',
                      currency: 'EUR',
                      item_category: 'informatique, java',
                      price: 2000,
                      quantity: 1
                    }]
                  })
        end
      end
    end

    context 'registrations controller' do
      let(:controller_name) { 'registrations' }

      context 'create action' do
        let(:action_name) { 'create' }

        it 'returns the correct payload' do
          expect(
            subject.send(:datalayer_actions_payload)
          ).to eq({
                    event: 'sign_up'
                  })
        end
      end
    end

    context 'sessions controller' do
      let(:controller_name) { 'sessions' }

      context 'create action' do
        let(:action_name) { 'create' }

        it 'returns the correct payload' do
          expect(
            subject.send(:datalayer_actions_payload)
          ).to eq({
                    event: 'sign_in'
                  })
        end
      end
    end

    context 'carts controller' do
      let(:controller_name) { 'carts' }

      context 'show action' do
        let(:action_name) { 'show' }

        it 'returns the correct payload' do
          expect(
            subject.send(:datalayer_actions_payload)
          ).to eq({
                    event: 'view_cart',
                    items: [{
                      item_id: product.id,
                      item_name: 'new program',
                      currency: 'EUR',
                      item_category: 'informatique, java',
                      price: 2000,
                      quantity: 1
                    }]
                  })
        end
      end

      context 'add action' do
        let(:action_name) { 'add' }

        it 'returns the correct payload' do
          expect(
            subject.send(:datalayer_actions_payload)
          ).to eq({
                    event: 'add_to_cart',
                    items: [{
                      item_id: product.id,
                      item_name: 'new program',
                      currency: 'EUR',
                      item_category: 'informatique, java',
                      price: 2000,
                      quantity: 1
                    }]
                  })
        end
      end

      context 'remove action' do
        let(:action_name) { 'remove' }

        it 'returns the correct payload' do
          expect(
            subject.send(:datalayer_actions_payload)
          ).to eq({
                    event: 'remove_from_cart',
                    items: [{
                      item_id: product.id,
                      item_name: 'new program',
                      currency: 'EUR',
                      item_category: 'informatique, java',
                      price: 2000,
                      quantity: 1
                    }]
                  })
        end
      end
    end

    context 'tickets controller' do
      let(:controller_name) { 'tickets' }

      context 'create action' do
        let(:action_name) { 'create' }

        it 'returns the correct payload' do
          expect(
            subject.send(:datalayer_actions_payload)
          ).to eq({
                    event: 'view_item',
                    items: [{
                      item_id: product.id,
                      item_name: 'new program',
                      currency: 'EUR',
                      item_category: 'informatique, java',
                      price: 2000,
                      quantity: 1
                    }]
                  })
        end
      end

    end

  end
end
