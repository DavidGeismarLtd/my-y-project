# == Schema Information
#
# Table name: test_models
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class TestModel < ApplicationRecord
  extend Mobility
  translates :slug, :name, type: :string, ransack: false

  extend FriendlyId
  friendly_id :name, use: :mobility
end
