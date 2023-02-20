# == Schema Information
#
# Table name: products_skills
#
#  id         :bigint           not null, primary key
#  product_id :bigint           not null
#  skill_id   :bigint           not null
#
# Indexes
#
#  index_products_skills_on_product_id  (product_id)
#  index_products_skills_on_skill_id    (skill_id)
#
# Foreign Keys
#
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (skill_id => three_sixty_learning_skills.id)
#
class ProductsSkill < ApplicationRecord
  belongs_to :product, touch: true
  belongs_to :skill, class_name: 'ThreeSixtyLearning::Skill'
end
