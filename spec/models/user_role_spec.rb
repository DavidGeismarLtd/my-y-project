# == Schema Information
#
# Table name: user_roles
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  role_id    :bigint           not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_user_roles_on_role_id              (role_id)
#  index_user_roles_on_user_id              (user_id)
#  index_user_roles_on_user_id_and_role_id  (user_id,role_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (role_id => roles.id)
#  fk_rails_...  (user_id => users.id)
#
# spec/models/user_role_spec.rb
require 'rails_helper'

RSpec.describe UserRole, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:role) }
  end

  describe 'validations' do
    subject { create(:user_role) }
    let(:user) { create(:user) }
    let(:role) { create(:role) }

    it 'validates uniqueness of role scoped to user' do
      create(:user_role, user:, role:)
      duplicate_user_role = build(:user_role, user:, role:)
      expect(duplicate_user_role).not_to be_valid
      expect(duplicate_user_role.errors[:user_id]).to include('Role already assigned to this user')
    end
  end
end
