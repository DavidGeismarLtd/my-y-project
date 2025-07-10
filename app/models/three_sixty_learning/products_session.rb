# == Schema Information
#
# Table name: three_sixty_learning_products_sessions
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  product_id :bigint           not null
#  session_id :bigint           not null
#
# Indexes
#
#  index_products_360_sessions_on_session_id                   (session_id)
#  index_three_sixty_learning_products_sessions_on_account_id  (account_id)
#  index_three_sixty_learning_products_sessions_on_product_id  (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (session_id => three_sixty_learning_sessions.id)
#
module ThreeSixtyLearning
  class ProductsSession < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :session, class_name: 'ThreeSixtyLearning::Session'
  end
end
