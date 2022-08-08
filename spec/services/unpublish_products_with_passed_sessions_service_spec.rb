require 'rails_helper'

RSpec.describe UnpublishProductsWithPassedSessionsService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config) }
    let(:program) do
      create(
        :program,
        account: account
      )
    end

    let!(:faulty_session) do
      create(
        :session,
        :passed,
        account: account,
        program: program
      )
    end
    let!(:faulty_product) do
      create(
        :product,
        account: account,
        learning_item: program,
        publication_status_fr: 'published',
        publication_status_en: 'published'
      )
    end

    it 'should unpublish the product with the passed session' do
      UnpublishProductsWithPassedSessionsService.call
      expect(faulty_product.publication_status_fr).to eq('draft')
      expect(faulty_product.publication_status_en).to eq('draft')
    end
  end
end
