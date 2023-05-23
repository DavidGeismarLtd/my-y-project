require 'rails_helper'

RSpec.describe 'Product - ProductRepository', type: :model do
  let(:account) { create(:account, :with_global_config, subdomain: 'my_random_subdomain') }
  let(:program) { create(:three_sixty_learning_program, account:) }
  let!(:product) do
    create(
      :product,
      learning_item: program,
      account:
    )
  end
  describe '.published_in_current_locale' do
    # context 'in french' do
    #   before do
    #     product.yunoo_title = 'Un titre yunoo a chercher'
    #     I18n.locale = :fr
    #   end
    #   context 'exact word search' do
    #     it 'returns the result' do
    #       expect(Product.search_by_yunoo_title('titre')).to eq([product])
    #     end
    #   end
    # end
  end
end
