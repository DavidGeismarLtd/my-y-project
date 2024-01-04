# == Schema Information
#
# Table name: yunoo_paths_steps
#
#  id            :bigint           not null, primary key
#  description   :text
#  name          :string
#  position      :integer
#  step_type     :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  account_id    :bigint           not null
#  step_id       :bigint
#  yunoo_path_id :bigint           not null
#
# Indexes
#
#  index_yunoo_paths_steps_on_account_id     (account_id)
#  index_yunoo_paths_steps_on_step           (step_type,step_id)
#  index_yunoo_paths_steps_on_yunoo_path_id  (yunoo_path_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (yunoo_path_id => yunoo_paths.id)
#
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
