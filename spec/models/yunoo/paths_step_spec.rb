# spec/models/yunoo/paths_step_spec.rb
require 'rails_helper'

RSpec.describe Yunoo::PathsStep, type: :model do
  let(:account) { create(:account) }
  let(:yunoo_path) { create(:yunoo_path, account:) }
  let(:yunoo_course) { create(:yunoo_course, account:) }
  subject { build(:yunoo_paths_step, path: yunoo_path, course: yunoo_course) }

  it 'has a valid factory' do
    expect(subject).to be_valid
  end

  describe 'associations' do
    it { is_expected.to belong_to(:path).class_name('Yunoo::Path') }
    it { is_expected.to belong_to(:step).polymorphic(true) }
    it { is_expected.to have_one(:self_ref).class_name('Yunoo::PathsStep') }
    it { is_expected.to have_one(:course).through(:self_ref).source(:step) }
  end

  # Add additional tests for specific methods, validations, or behaviors if needed
end
