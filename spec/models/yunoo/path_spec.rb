# == Schema Information
#
# Table name: yunoo_paths
#
#  id         :bigint           not null, primary key
#  identifier :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_paths_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_yunoo_paths_on_account_id           (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
require 'rails_helper'

RSpec.describe Yunoo::Path, type: :model do
  subject { build(:yunoo_path) }

  it 'has a valid factory' do
    expect(subject).to be_valid
  end

  describe 'associations' do
    it { is_expected.to belong_to(:account) }
    it { is_expected.to have_many(:paths_steps).dependent(:destroy) }
    it { is_expected.to have_many(:courses).through(:paths_steps) }
  end

  describe '#short_yunoo_title' do
    it 'truncates the name to 69 characters' do
      subject.name = 'a' * 100
      expect(subject.short_yunoo_title.length).to eq(69)
    end
  end

  describe '#lms_access_url' do
    # Test the method's return value
  end

  describe '#lms_name' do
    it 'returns the name' do
      expect(subject.lms_name).to eq(subject.name)
    end
  end

  describe '#total_steps' do
    it 'returns the number of paths steps' do
      expect(subject.total_steps).to eq(subject.paths_steps.count)
    end
  end

  describe '#image_cover_url_with_fallbacks' do
    context 'when image cover is attached' do
      it 'returns the image cover URL' do
        subject_with_cover = create(:yunoo_path, :with_image_cover)
        expect(subject_with_cover.image_cover_url_with_fallbacks).to include('cloudinary')
      end
    end

    context 'when image cover is not attached' do
      it 'returns the default image cover URL' do
        expect(subject.image_cover_url_with_fallbacks).to eq(Yunoo::Path::DEFAULT_IMG_COVER)
      end
    end
  end

  describe '#visible_elements' do
    it 'returns associated courses' do
      expect(subject.visible_elements).to eq(subject.courses)
    end
  end

  # Add additional tests for other methods and behaviors
end
