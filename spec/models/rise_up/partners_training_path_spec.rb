# == Schema Information
#
# Table name: rise_up_partners_training_paths
#
#  id               :bigint           not null, primary key
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  account_id       :bigint           not null
#  partner_id       :bigint           not null
#  training_path_id :bigint           not null
#
# Indexes
#
#  index_rise_up_partners_training_paths_on_account_id        (account_id)
#  index_rise_up_partners_training_paths_on_partner_id        (partner_id)
#  index_rise_up_partners_training_paths_on_training_path_id  (training_path_id)
#  index_unique_partners_training_paths                       (account_id,partner_id,training_path_id) UNIQUE
#
require 'rails_helper'

RSpec.describe RiseUp::PartnersTrainingPath, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
