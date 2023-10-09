# == Schema Information
#
# Table name: frequently_asked_questions
#
#  id         :bigint           not null, primary key
#  identifier :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_frequently_asked_questions_on_account_id                 (account_id)
#  index_frequently_asked_questions_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
require 'rails_helper'

RSpec.describe FrequentlyAskedQuestion, type: :model do
  it 'creates a FAQ item in DB' do
    expect { create(:frequently_asked_question) }.to change { described_class.count }.by(1)
  end
end
