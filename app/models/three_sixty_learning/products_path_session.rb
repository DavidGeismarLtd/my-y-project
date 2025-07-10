# == Schema Information
#
# Table name: three_sixty_learning_products_path_sessions
#
#  id              :bigint           not null, primary key
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  path_session_id :bigint           not null
#  product_id      :bigint           not null
#
# Indexes
#
#  index_products_360_path_sessions_on_path_session_id              (path_session_id)
#  index_three_sixty_learning_products_path_sessions_on_account_id  (account_id)
#  index_three_sixty_learning_products_path_sessions_on_product_id  (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#
module ThreeSixtyLearning
  class ProductsPathSession < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :path_session
  end
end
