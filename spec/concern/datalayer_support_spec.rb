require 'rails_helper'

RSpec.describe DatalayerSupport do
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

  create(
    :program_skill,
    program: program,
    skill: informatique_skill,
    visible: true
  )
  create(
    :program_skill,
    program: program,
    skill: java_skill,
    visible: true
  )

  create(
    :program_skill,
    program: program,
    skill: social_skill,
    visible: false
  )

  let(:product) do
    create(:product, item: program, account: account, price_cents: 2000)
  end
  subject do
    # Object.new.extend(DatalayerSupport).send(:datalayer_actions_payload)
    Class.new(ApplicationController).include(DatalayerSupport)
  end

  describe '#datalayer_actions_payload' do
    context 'programs controller' do
      before do
        allow(ApplicationController).to receive(:controller_name).and_return('programs')
      end
      context 'show action' do
        it 'returns the correct payload' do
          allow(ApplicationController).to receive(:action_name).and_return('show')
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

    context 'registrations controller' do
      allow(subject).to receive(controller_name).and_return('registrations')
      context 'create action' do
        allow(subject).to receive(action_name).and_return('create')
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
      allow(subject).to receive(controller_name).and_return('sessions')
      context 'create action' do
        allow(subject).to receive(action_name).and_return('create')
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
      allow(subject).to receive(controller_name).and_return('carts')
      context 'show action' do
        allow(subject).to receive(action_name).and_return('show')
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
        allow(subject).to receive(action_name).and_return('add')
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
        allow(subject).to receive(action_name).and_return('remove')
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
      allow(subject).to receive(controller_name).and_return('tickets')
      context 'create action' do
        allow(subject).to receive(action_name).and_return('create')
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
