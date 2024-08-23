# spec/services/alerts/fetch_products_associated_with_archived_lms_objects_service_spec.rb
require 'rails_helper'

RSpec.describe Alerts::FetchProductsAssociatedWithArchivedLmsObjectsService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, lms_type:) }
  let(:service) { described_class.new(account:) }
  let(:product) { create(:product, account:) }

  before do
    allow(account).to receive(:products).and_return([product])
  end

  describe '#call' do
    context 'when the product has an archived learning item' do
      before do
        allow(product).to receive(:learning_item).and_return(double('LearningItem', archived?: true))
      end

      let(:lms_type) { 'moodle' }

      it 'includes the product with the archived learning item' do
        result = service.call
        expect(result).to include(
          product:,
          archived_learning_item: product.learning_item,
          archived_groups: []
        )
      end
    end

    context 'when the product has archived groups in ThreeSixtyLearning' do
      let(:lms_type) { 'three_sixty_learning' }
      let(:archived_group) { double('ThreeSixtyLearningGroup', archived?: true) }
      let(:active_group) { double('ThreeSixtyLearningGroup', archived?: false) }

      before do
        allow(product).to receive(:three_sixty_learning_groups).and_return([archived_group, active_group])
        allow(product).to receive(:learning_item).and_return(nil)
      end

      it 'includes the product with the archived groups' do
        result = service.call
        expect(result).to include(
          product:,
          archived_learning_item: nil,
          archived_groups: [archived_group]
        )
      end
    end

    context 'when the product has archived groups in RiseUp' do
      let(:lms_type) { 'rise_up' }
      let(:archived_group) { double('RiseUpGroup', archived?: true) }
      let(:active_group) { double('RiseUpGroup', archived?: false) }

      before do
        allow(product).to receive(:rise_up_groups).and_return([archived_group, active_group])
        allow(product).to receive(:learning_item).and_return(nil)
      end

      it 'includes the product with the archived groups' do
        result = service.call
        expect(result).to include(
          product:,
          archived_learning_item: nil,
          archived_groups: [archived_group]
        )
      end
    end

    context 'when the product has archived groups in Moodle' do
      let(:lms_type) { 'moodle' }
      let(:archived_group) { double('MoodleGroup', archived?: true) }
      let(:active_group) { double('MoodleGroup', archived?: false) }

      before do
        allow(product).to receive(:moodle_groups).and_return([archived_group, active_group])
        allow(product).to receive(:learning_item).and_return(nil)
      end

      it 'includes the product with the archived groups' do
        result = service.call
        expect(result).to include(
          product:,
          archived_learning_item: nil,
          archived_groups: [archived_group]
        )
      end
    end

    context 'when the product has no archived items or groups' do
      let(:lms_type) { 'moodle' }

      before do
        allow(product).to receive(:learning_item).and_return(double('LearningItem', archived?: false))
        allow(product).to receive(:moodle_groups).and_return([double('MoodleGroup', archived?: false)])
      end

      it 'does not include the product' do
        result = service.call
        expect(result).to be_empty
      end
    end

    context 'when there are multiple products' do
      let(:lms_type) { 'moodle' }
      let(:archived_group) { double('MoodleGroup', archived?: true) }
      let(:active_group) { double('MoodleGroup', archived?: false) }
      let(:product2) { create(:product, account:) }

      before do
        allow(account).to receive(:products).and_return([product, product2])
        allow(product).to receive(:moodle_groups).and_return([archived_group])
        allow(product2).to receive(:learning_item).and_return(double('LearningItem', archived?: true))
      end

      it 'includes only products with archived items or groups' do
        result = service.call
        expect(result.size).to eq(2)
        expect(result).to include(
          {
            product:,
            archived_learning_item: nil,
            archived_groups: [archived_group]
          },
          {
            product: product2,
            archived_learning_item: product2.learning_item,
            archived_groups: []
          }
        )
      end
    end
  end
end
