require 'rails_helper'

RSpec.describe DatalayerSupport do
  subject do
    # Object.new.extend(DatalayerSupport).send(:datalayer_actions_payload)
    Class.new.include(DatalayerSupport).send(:datalayer_actions_payload)
  end

  describe '#set_datalayer', wip: true do
    context 'programs controller' do
      context 'show action' do
        it 'works' do
        end
      end
    end
    context 'registrations controller' do
      context 'create action' do
        it 'works' do
        end
      end
    end

    context 'sessions controller' do
      context 'create action' do
        it 'works' do
        end
      end
    end

    context 'carts controller' do
      context 'show action' do
        it 'works' do
        end
      end
      context 'add action' do
        it 'works' do
        end
      end
      context 'remove action' do
        it 'works' do
        end
      end
    end

    context 'tickets controller' do
      context 'create action' do
        it 'works' do
        end
      end
    end
  end
end
