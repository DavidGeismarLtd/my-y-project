require 'rails_helper'

RSpec.describe Yunoo::PathPolicy do
  include_context 'policy spec setup'

  describe '#show?' do
    let(:record) { create(:yunoo_path, account:) }

    context 'when the user is an admin' do
      let(:user) { admin }

      it 'returns true' do
        policy = Yunoo::PathPolicy.new(user, record)
        expect(policy.show?).to be true
      end
    end

    context 'when the user is not an admin but has access to the learning item' do
      let(:user) { customer }

      before do
        allow(user).to receive(:has_access_to_learning_item?).with(record).and_return(true)
      end

      it 'returns true' do
        policy = Yunoo::PathPolicy.new(user, record)
        expect(policy.show?).to be true
      end
    end

    context 'when the user does not have access to the learning item' do
      let(:user) { customer }

      before do
        allow(user).to receive(:has_access_to_learning_item?).with(record).and_return(false)
      end

      it 'returns false' do
        policy = Yunoo::PathPolicy.new(user, record)
        expect(policy.show?).to be false
      end
    end
  end
end

RSpec.describe Yunoo::PathPolicy::Scope do
  include_context 'policy spec setup'

  describe 'resolve' do
    let(:yunoo_paths) { create_list(:yunoo_path, 3, account:) }

    context 'when the user is an admin' do
      let(:user) { admin }
      let(:scope) { Yunoo::Path.all }

      it 'returns all yunoo paths' do
        policy_scope = Yunoo::PathPolicy::Scope.new(user, scope).resolve
        expect(policy_scope).to match_array(yunoo_paths)
      end
    end

    context 'when the user is not an admin' do
      let(:user) { customer }
      let(:scope) { Yunoo::Path.all }

      before do
        allow(user).to receive(:yunoo_paths).and_return(yunoo_paths)
      end

      it 'returns yunoo paths accessible to the user' do
        policy_scope = Yunoo::PathPolicy::Scope.new(user, scope).resolve
        expect(policy_scope).to match_array(yunoo_paths)
      end
    end
  end
end
