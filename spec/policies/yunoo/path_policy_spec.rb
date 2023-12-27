require 'rails_helper'

RSpec.describe Yunoo::PathPolicy do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:admin) { create(:user, :admin, account:) }
  let(:path) { create(:path, account:) }

  subject { described_class }

  permissions :show? do
    it 'grants access if user is an admin' do
      expect(subject).to permit(admin, path)
    end

    it 'grants access if user has access to the path' do
      allow(user).to receive(:has_access_to_learning_item?).with(path).and_return(true)
      expect(subject).to permit(user, path)
    end

    it 'denies access if user does not have access to the path' do
      allow(user).to receive(:has_access_to_learning_item?).with(path).and_return(false)
      expect(subject).not_to permit(user, path)
    end
  end
end

require 'rails_helper'

RSpec.describe Yunoo::PathPolicy::Scope do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:admin) { create(:user, :admin, account:) }
  let(:non_admin) { create(:user, account:) }
  let!(:admin_paths) { create_list(:yunoo_path, 3, account:) }
  let!(:non_admin_paths) { create_list(:yunoo_path, 2, users: [non_admin]) }

  describe 'Scope' do
    context 'when user is admin' do
      it 'returns all paths' do
        result = Yunoo::PathPolicy::Scope.new(admin, Path.all).resolve
        expect(result).to match_array(Path.all)
      end
    end

    context 'when user is not admin' do
      it 'returns paths accessible to non-admin user' do
        accessible_paths = non_admin.yunoo_paths
        result = Yunoo::PathPolicy::Scope.new(non_admin, Path.all).resolve
        expect(result).to match_array(accessible_paths)
      end

      it 'does not return paths inaccessible to non-admin user' do
        inaccessible_paths = admin_paths - non_admin_paths
        result = Yunoo::PathPolicy::Scope.new(non_admin, Path.all).resolve
        expect(result).not_to include(*inaccessible_paths)
      end
    end
  end
end
