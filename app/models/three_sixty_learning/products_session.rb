# == Schema Information
#
# Table name: products_three_sixty_learning_sessions
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint
#  product_id :bigint
#  session_id :bigint
#
# Indexes
#
#  index_products_360_sessions_on_session_id                   (session_id)
#  index_products_three_sixty_learning_sessions_on_account_id  (account_id)
#  index_products_three_sixty_learning_sessions_on_product_id  (product_id)
#
module ThreeSixtyLearning
  class ProductsSession < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :session, class_name: 'ThreeSixtyLearning::Session'
  end
end
