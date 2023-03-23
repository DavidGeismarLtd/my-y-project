# == Schema Information
#
# Table name: products_three_sixty_learning_path_sessions
#
#  id              :bigint           not null, primary key
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint
#  path_session_id :bigint
#  product_id      :bigint
#
# Indexes
#
#  index_products_360_path_sessions_on_path_session_id              (path_session_id)
#  index_products_three_sixty_learning_path_sessions_on_account_id  (account_id)
#  index_products_three_sixty_learning_path_sessions_on_product_id  (product_id)
#
module ThreeSixtyLearning
  class ProductsPathSession < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :path_session
  end
end
