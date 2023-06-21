# frozen_string_literal: true

# == Schema Information
#
# Table name: programs
#
#  id                  :bigint           not null, primary key
#  default_lms_image   :jsonb            not null
#  duration_in_hours   :integer          default(0)
#  duration_in_minutes :integer          default(0)
#  lms_data            :jsonb            not null
#  lms_name            :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  author_id           :bigint
#  lms_id              :string
#
# Indexes
#
#  index_programs_on_account_id             (account_id)
#  index_programs_on_author_id              (author_id)
#  index_programs_on_lms_data               (lms_data) USING gin
#  index_programs_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (author_id => authors.id)
#
require 'rails_helper'

RSpec.describe ThreeSixtyLearning::Program, type: :model do
  let!(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr,
      :with_shop
    )
  end
  describe '.upsert_from_360' do
    let(:lms_program) do
      Learning360::ProgramTemplate.new(
        {
          '_id' => '5f58f89755fcd368997fbcf9',
          'name' => "Parodontologie\n",
          'description' => 'Un cours de parodonto',
          'author' => 'test_author@gmail.com',
          'skills' => ['ruby'],
          'elements' => [{
            _id: '12378'
          }]
        }
      )
    end

    before do
      allow(FastImage).to receive(:size).and_return([266, 56])
      ThreeSixtyLearning::Program.upsert_from_360(lms_program, account.id)
    end

    context('with existing program') do
      let!(:existing_program) do
        create(
          :three_sixty_learning_program,
          account:,
          lms_data: {
            '_id' => '5f58f89755fcd368997fbcf9'
          }
        )
      end
      it 'updates the program lms_data' do
        expect(ThreeSixtyLearning::Program.first.lms_data['name']).to eq "Parodontologie\n"
      end
    end

    context('without an existing author') do
      it 'creates the author' do
        expect(Author.first.email).to eq 'test_author@gmail.com'
      end

      it 'associates the author with the program' do
        expect(ThreeSixtyLearning::Program.first.author.id).to eq Author.first.id
      end
    end

    context('with an existing author') do
      let!(:existing_author) do
        create(
          :author,
          email: 'test_author@gmail.com',
          account:
        )
      end
      it 'associates the author with the program' do
        expect(ThreeSixtyLearning::Program.first.author.email).to eq 'test_author@gmail.com'
      end
    end
  end
end
