require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'three_sixty_learning', 'direct_buy_api_calls_context')
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')

RSpec.shared_context 'three_sixty_learning/direct_buy', shared_context: :metadata do
  include_context 'direct_buy_context'
  include_context 'three_sixty_learning/direct_buy_api_calls_context'
end
