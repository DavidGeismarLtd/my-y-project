# == Schema Information
#
# Table name: learning_items_payment_links
#
#  id                 :bigint           not null, primary key
#  learning_item_type :string           not null
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  learning_item_id   :bigint           not null
#  payment_link_id    :bigint           not null
#
# Indexes
#
#  index_learning_items_payment_links_on_learning_item    (learning_item_type,learning_item_id)
#  index_learning_items_payment_links_on_payment_link_id  (payment_link_id)
#
# Foreign Keys
#
#  fk_rails_...  (payment_link_id => payment_links.id)
#
class LearningItemsPaymentLink < ApplicationRecord
  include Learnable
  belongs_to :payment_link

  validates :learning_item_type, presence: true
  validates :learning_item_id, presence: true
end
