# == Schema Information
#
# Table name: rise_up_partners_trainings
#
#  id          :bigint           not null, primary key
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#  partner_id  :bigint           not null
#  training_id :bigint           not null
#
# Indexes
#
#  index_rise_up_partners_trainings_on_account_id   (account_id)
#  index_rise_up_partners_trainings_on_partner_id   (partner_id)
#  index_rise_up_partners_trainings_on_training_id  (training_id)
#  index_unique_partners_trainings                  (account_id,partner_id,training_id) UNIQUE
#
require 'rails_helper'

RSpec.describe RiseUp::PartnersTraining, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
