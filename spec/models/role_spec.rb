# == Schema Information
#
# Table name: roles
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_roles_on_name  (name) UNIQUE
#
# spec/models/role_spec.rb
require 'rails_helper'

RSpec.describe Role, type: :model do
  it 'has a valid factory' do
    expect(build(:role)).to be_valid
  end

  it 'is invalid without a name' do
    role = build(:role, name: nil)
    expect(role).not_to be_valid
    expect(role.errors[:name]).to include("can't be blank")
  end

  it 'is invalid with a duplicate name' do
    create(:role, name: 'Admin')
    role = build(:role, name: 'Admin')
    expect(role).not_to be_valid
    expect(role.errors[:name]).to include('has already been taken')
  end

  describe 'associations' do
    it { should have_many(:user_roles).dependent(:destroy) }
    it { should have_many(:users).through(:user_roles) }
  end
end
