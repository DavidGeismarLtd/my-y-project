# == Schema Information
#
# Table name: frequently_asked_questions_products
#
#  id                           :bigint           not null, primary key
#  account_id                   :bigint           not null
#  frequently_asked_question_id :bigint           not null
#  product_id                   :bigint           not null
#
# Indexes
#
#  index_faqs_products_on_faq_id                            (frequently_asked_question_id)
#  index_frequently_asked_questions_products_on_account_id  (account_id)
#  index_frequently_asked_questions_products_on_product_id  (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (frequently_asked_question_id => frequently_asked_questions.id)
#  fk_rails_...  (product_id => products.id)
#
class FrequentlyAskedQuestionsProduct < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :frequently_asked_question
  belongs_to :product
end
