# frozen_string_literal: true

# == Schema Information
#
# Table name: programs
#
#  id                        :bigint           not null, primary key
#  best_seller_tag           :boolean
#  default_lms_image         :jsonb            not null
#  description               :text
#  duration_in_hours         :integer          default(0)
#  duration_in_minutes       :integer          default(0)
#  goals                     :text
#  header_video              :string
#  headline                  :string
#  lms_data                  :jsonb            not null
#  lms_title                 :string
#  meta_description          :text
#  og_description            :text
#  og_title                  :string
#  publication_status        :string           default("draft")
#  seo_title                 :string
#  session_subscription_mode :string           default("unique")
#  short_description         :string
#  upcoming_date             :date
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  author_id                 :bigint
#
# Indexes
#
#  index_programs_on_account_id  (account_id)
#  index_programs_on_author_id   (author_id)
#  index_programs_on_lms_data    (lms_data) USING gin
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (author_id => authors.id)
#
require 'rails_helper'

RSpec.describe Program, type: :model do
  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program'
    )
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end

  describe '#open_for_registrations_session' do
    context 'when session_subscription_mode sliding' do
      let(:program_with_sessions) { create(:program, :sliding, account: account) }
      let(:start_date) {}
      it 'returns the session with the min start date in the future' do
        create(
          :session,
          program: program_with_sessions,
          account: account,
          lms_data: {
            '_id' => '123',
            'startDate' => 1.month.ago.iso8601
          }
        )
        create(
          :session,
          program: program_with_sessions,
          account: account,
          lms_data: {
            '_id' => '234',
            'startDate' => 1.month.from_now.iso8601
          }
        )
        open_session = program_with_sessions.open_for_registrations_session
        expect(open_session._id).to eq '234'
      end
    end

    context 'when session_subscription_mode unique' do
      it 'returns the min start date in the past as long as the end_date is in the future' do
        program_with_sessions = create(:program, :unique, account: account)
        create(
          :session,
          program: program_with_sessions,
          account: account,
          lms_data: {
            '_id' => '123',
            'startDate' => 1.month.ago.iso8601,
            'endDate' => 1.month.from_now.iso8601
          }
        )
        create(
          :session,
          program: program_with_sessions,
          account: account,
          lms_data: {
            '_id' => '234',
            'startDate' => 1.month.ago.iso8601,
            'endDate' => 1.month.from_now.iso8601
          }
        )
        open_session = program_with_sessions.open_for_registrations_session
        expect(open_session._id).to eq '123'
      end
    end

    context 'when session_subscription_mode selectable' do
      it 'returns the min start date in the past as long as the end_date is in the future' do
        program_with_sessions = create(:program, :selectable, account: account)
        create(
          :session,
          program: program_with_sessions,
          account: account,
          lms_data: {
            '_id' => '123',
            'startDate' => 1.month.ago.iso8601,
            'endDate' => 1.month.from_now.iso8601
          }
        )
        create(
          :session,
          program: program_with_sessions,
          account: account,
          lms_data: {
            '_id' => '234',
            'startDate' => 1.month.ago.iso8601,
            'endDate' => 1.month.from_now.iso8601
          }
        )
        open_session = program_with_sessions.open_for_registrations_session
        expect(open_session._id).to eq '123'
      end
    end
  end
  describe '.create_or_update_from_360' do
    let(:lms_program) do
      Learning360::ProgramTemplate.new(
        {
          '_id' => '5f58f89755fcd368997fbcf9',
          'name' => "Parodontologie\n",
          'description' => 'Un cours de parodonto',
          'author' => 'test_author@gmail.com',
          'skills' => ['ruby'],
          'elements' => [{
            '_id': '12378'
          }]
        }
      )
    end

    before do
      allow(FastImage).to receive(:size).and_return([266, 56])
      existing_program
      existing_author
      Program.create_or_update_from_360(lms_program)
    end

    context('with existing program') do
      let(:existing_program) do
        create(
          :program,
          account: account,
          lms_data: {
            '_id' => '5f58f89755fcd368997fbcf9'
          }
        )
      end
      let(:existing_author) { nil }

      it 'updates the program lms_data' do
        expect(Program.first.lms_data['name']).to eq "Parodontologie\n"
      end
    end

    context('without existing program') do
      let(:existing_program) do
        nil
      end
      let(:existing_author) { nil }
      it 'creates the program' do
        expect(Program.first.yunoo_title).to eq "Parodontologie\n"
      end
    end

    context('without an existing author') do
      let(:existing_program) do
        nil
      end
      let(:existing_author) { nil }
      it 'creates the author' do
        expect(Author.first.email).to eq 'test_author@gmail.com'
      end

      it 'associates the author with the program' do
        expect(Program.first.author.id).to eq Author.first.id
      end
    end

    context('with an existing author') do
      let(:existing_program) do
        nil
      end
      let(:existing_author) do
        create(
          :author,
          email: 'test_author@gmail.com'
        )
      end
      it 'associates the author with the program' do
        expect(Program.first.author.email).to eq 'test_author@gmail.com'
      end
    end
  end

  describe '#yunoo_title' do
    context 'the title is translatable' do
      let(:program) do
        create(:program).tap do |program|
          program.yunoo_title_en = 'English name'
          program.yunoo_title_fr = 'French name'
          program.save!
        end
      end

      it 'returns the title in english with english locale' do
        I18n.with_locale(:en) do
          expect(program.yunoo_title).to eq('English name')
        end
      end

      it 'returns the title in english with english locale' do
        I18n.with_locale(:fr) do
          expect(program.yunoo_title).to eq('French name')
        end
      end
    end
  end

  describe 'translatable slugs' do
    let(:program) do
      create(:program, yunoo_title_en: 'English name', yunoo_title_fr: 'French name')
    end

    describe 'slug generation on creation' do
      it 'generates slug on creation' do
        I18n.with_locale(:en) do
          expect(program.yunoo_title).to eq('English name')
        end

        I18n.with_locale(:fr) do
          expect(program.yunoo_title).to eq('French name')
        end

        I18n.with_locale(:en) do
          expect(program.slug).to eq('english-name')
        end

        I18n.with_locale(:fr) do
          program.save!
          expect(program.slug).to eq('french-name-1')
        end
      end
    end

    describe 'slug re-generation' do
      it 'should regenerate the slug when the title is updated' do
        I18n.with_locale(:en) do
          expect(program.slug).to eq('english-name')
          program.update!(yunoo_title_en: 'New english name')

          expect(program.slug).to eq('new-english-name-1')
        end

        I18n.with_locale(:fr) do
          program.save!
          expect(program.slug).to eq('french-name-1')
        end
      end
    end
  end
end
