require 'rails_helper'

RSpec.describe CartItem, type: :model do
  # let(:cart_item) { CartItem.new }
  # let(:account) { create(:account, :with_default_currency_usd, :with_currency_eur, :with_default_language_fr) }
  # describe '#product' do
  #   it 'returns the associated product' do
  #     product = create(:product, account:)
  #     cart_item.product_id = product.id

  #     expect(cart_item.product).to eq(product)
  #   end
  # end

  # describe '#product_learning_item' do
  #   it 'returns the learning item associated with the product' do
  #     learning_item = create(:three_sixty_learning_group, account:)
  #     product = create(:product, account:, learning_item:)
  #     cart_item.product_id = product.id

  #     expect(cart_item.product_learning_item).to eq(learning_item)
  #   end
  # end

  # describe '#serialize' do
  #   it 'returns serialized cart item' do
  #     cart_item.product_id = 1
  #     cart_item.learning_item_global_id = 'global_id'
  #     cart_item.quantity = 2
  #     cart_item.currency = 'USD'

  #     serialized_item = cart_item.serialize

  #     expect(serialized_item[:product_id]).to eq(cart_item.product_id)
  #     expect(serialized_item[:learning_item_global_id]).to eq(cart_item.learning_item_global_id)
  #     expect(serialized_item[:quantity]).to eq(cart_item.quantity)
  #     expect(serialized_item[:currency]).to eq(cart_item.currency)
  #   end
  # end

  # describe '#serialize_with_total_without_tax' do
  #   it 'returns serialized cart item with total without tax' do
  #     product = create(:product, account:)
  #     cart_item.product_id = product.id
  #     cart_item.learning_item_global_id = 'global_id'
  #     cart_item.quantity = 2
  #     cart_item.currency = 'USD'

  #     allow(FetchDisplayPriceService).to receive(:call).and_return(500)

  #     serialized_item = cart_item.serialize_with_total_without_tax

  #     expect(serialized_item[:product_id]).to eq(cart_item.product_id)
  #     expect(serialized_item[:learning_item_global_id]).to eq(cart_item.learning_item_global_id)
  #     expect(serialized_item[:quantity]).to eq(cart_item.quantity)
  #     expect(serialized_item[:total_without_tax_cents]).to eq(cart_item.total_without_tax_cents)
  #     expect(serialized_item[:currency]).to eq(cart_item.currency)
  #   end
  # end

  # describe '#total_without_tax_cents' do
  #   it 'calculates the total without tax in cents' do
  #     product = create(:product, account:)
  #     cart_item.product_id = product.id
  #     cart_item.currency = 'USD'
  #     cart_item.quantity = 2

  #     allow(FetchDisplayPriceService).to receive(:call).and_return(500)

  #     expect(cart_item.total_without_tax_cents).to eq(1000)
  #   end
  # end

  # describe '#quantity' do
  #   it 'returns the quantity' do
  #     expect(cart_item.quantity).to eq(1)
  #   end

  #   it 'returns the specified quantity' do
  #     cart_item.quantity = 2

  #     expect(cart_item.quantity).to eq(2)
  #   end
  # end

  # describe '#learning_item' do
  #   it 'returns the associated learning item' do
  #     learning_item = create(:three_sixty_learning_group, account:)
  #     cart_item.learning_item_global_id = learning_item.to_global_id.to_s

  #     expect(cart_item.learning_item).to eq(learning_item)
  #   end
  # end

  # describe '#learning_item_relates_to_product' do
  #   # it 'adds an error if the learning item does not relate to the product' do
  #   #   learning_item = create(:three_sixty_learning_group, account:)
  #   #   product = create(:product, account:, program: create(:three_sixty_learning_group, account:))
  #   #   cart_item.product_id = product.id
  #   #   cart_item.learning_item_global_id = learning_item.to_global_id.to_s

  #   #   expect(cart_item).to be_invalid
  #   #   expect(cart_item.errors[:base]).to include(:invalid_learning_item_for_product)
  #   # end

  #   # it 'does not add an error if the learning item relates to the product' do
  #   #   program = create(:three_sixty_learning_program, :with_future_start_date_sessions, account:)
  #   #   session = create(:three_sixty_learning_session, program: program, account:)
  #   #   product = create(:product, account:, learning_item: program, sessions_selection_mode: "automatic_earliest_start_date_with_future_end_date")
  #   #   cart_item.product_id = product.id
  #   #   cart_item.learning_item_global_id = session.to_global_id.to_s

  #   #   expect(cart_item).to be_valid
  #   # end

  #   it 'does not add an error if the learning item program matches the product learning item' do
  #     program = create(:three_sixty_learning_program, account:)
  #     session = create(:three_sixty_learning_session, account:, program:)
  #     product = create(:product, account:, learning_item: session)
  #     cart_item.product_id = product.id
  #     cart_item.learning_item_global_id = session.to_global_id.to_s

  #     expect(cart_item).to be_valid
  #   end
  # end
end
