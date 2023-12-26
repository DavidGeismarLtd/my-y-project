# spec/models/yunoo/paths_step_spec.rb
require 'rails_helper'

RSpec.describe Yunoo::PathsStep, type: :model do
  subject { build(:yunoo_paths_step) }

  it 'has a valid factory' do
    expect(subject).to be_valid
  end

  describe 'associations' do
    it { is_expected.to belong_to(:path).class_name('Yunoo::Path') }
    it { is_expected.to belong_to(:step).polymorphic(true) }
    it { is_expected.to have_one(:self_ref).class_name('PathsStep') }
    it { is_expected.to have_one(:course).through(:self_ref).source(:step) }
  end

  describe 'modules' do
    it { is_expected.to include_module(Tenantable) }
  end

  # Add additional tests for specific methods, validations, or behaviors if needed
end
