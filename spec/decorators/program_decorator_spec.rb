require 'rails_helper'
# spec path/to/my_spec.rb -e "focus"
# need to be updated with the latest cart ctas
describe ProgramDecorator do
  describe '#program_cta' do
    let(:account) { create(:account, :with_active_premium_plan, subdomain: 'test-program') }
    context 'upcoming' do
      context 'with no date' do
        let(:program) { create(:program, :upcoming, account: account) }
        it 'should return the upcoming cta' do
          subject = ProgramDecorator.new(program)
          cta = subject.program_cta('test-class', 'test-id', {})
          expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
        end
      end
      context 'with upcoming date' do
        let(:program) do
          create(
            :program,
            :upcoming,
            upcoming_date: Date.new(2020, 12, 23),
            account: account
          )
        end
        it 'should return the upcoming cta with the upcoming date' do
          subject = ProgramDecorator.new(program)
          cta = subject.program_cta('test-class', 'test-id', {})
          expect(cta).to have_text('À partir du 23. déc. 2020')
        end
      end
    end
    context 'published' do
      context 'with no direct product and no session with product' do
        let(:program) { create(:program, :published, account: account) }
        it 'should return the upcoming cta' do
          subject = ProgramDecorator.new(program)
          cta = subject.program_cta('test-class', 'test-id', {})
          expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
        end
      end
      context 'and selectable' do
        context 'with no product' do
          let(:program) { create(:program, :published, :selectable, account: account) }
          it 'should return the upcoming cta' do
            subject = ProgramDecorator.new(program)
            cta = subject.program_cta('test-class', 'test-id', {})
            expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
          end
        end

        context 'with direct product' do
          context 'with no session with future end date' do
            let(:program) { create(:program, :published, :selectable, account: account) }
            let!(:product) { create(:product, item: program, account: account) }
            it 'should return the upcoming cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
            end
          end
        end

        context 'with no direct product' do
          context 'with session with future start_date and end_date' do
            let(:program) { create(:program, :published, :selectable, account: account)}
            let!(:session) { create(:session, :with_future_start_date_and_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: session, account: account) }
            it 'should return the selectable cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.show.session_selectable_cta'))
            end
          end

          context 'with session with passed start_date and future end_date' do
            let(:program) { create(:program, :published, :selectable, account: account)}
            let!(:session) { create(:session, :with_passed_start_date_and_future_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: session, account: account) }
            it 'should return the selectable cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.show.session_selectable_cta'))
            end
          end

          context 'with session with passed start_date and end_date' do
            let(:program) { create(:program, :published, :selectable, account: account)}
            let!(:session) { create(:session, :passed, program: program, account: account)}
            let!(:product) { create(:product, item: session, account: account) }
            it 'should return the upcoming cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
            end
          end
        end
      end
      context 'sliding' do
        context 'with no product' do
          context 'with no product' do
            let(:program) { create(:program, :published, :sliding, account: account)}
            it 'should return the upcoming cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
            end
          end
        end
        context 'with direct product' do
          context 'with session with_passed_start_date_and_future_end_date' do
            let(:program) { create(:program, :published, :sliding, account: account)}
            let!(:session) { create(:session, :with_passed_start_date_and_future_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: program, account: account) }
            it 'should return the upcoming cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
            end
          end
          context 'with session with_future_start_date_and_future_end_date' do
            let(:program) { create(:program, :published, :sliding, account: account)}
            let!(:session) { create(:session, :with_future_start_date_and_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: program, account: account) }
            let(:subject) { ProgramDecorator.new(program) }
            let(:cta) { subject.program_cta('test-class', 'test-id', {}) }

            describe 'should return the buy cta' do
              it 'should have the buy cta text' do
                expect(cta).to have_text(I18n.t('views.programs.show.buy_now_cta'))
              end

              it 'should have ther right attributes'
            end
          end
        end
        context 'with product on associated session' do
          context 'with session with_future_start_date_and_future_end_date' do
            let(:program) { create(:program, :published, :sliding, account: account)}
            let!(:session) { create(:session, :with_future_start_date_and_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: session, account: account) }
            it 'should return the upcoming cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
            end
          end
        end
      end

      context 'unique' do
        context 'with no product' do
          let(:program) { create(:program, :published, :unique, account: account)}
          it 'should return the upcoming cta' do
            subject = ProgramDecorator.new(program)
            cta = subject.program_cta('test-class', 'test-id', {})
            expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
          end
        end
        context 'with direct product' do
          context 'with session with_passed_start_date_and_future_end_date' do
            let(:program) { create(:program, :published, :unique, account: account)}
            let!(:session) { create(:session, :with_passed_start_date_and_future_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: program, account: account) }
            it 'should return the buy cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.show.buy_now_cta'))
            end
          end
          context 'with session with_future_start_date_and_future_end_date' do
            let(:program) { create(:program, :published, :unique, account: account)}
            let!(:session) { create(:session, :with_future_start_date_and_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: program, account: account) }
            let(:subject) { ProgramDecorator.new(program) }
            let(:cta) { subject.program_cta('test-class', 'test-id', {}) }

            describe 'should return the buy cta' do
              it 'should have the buy cta text' do
                expect(cta).to have_text(I18n.t('views.programs.show.buy_now_cta'))
              end

              it 'should have ther right attributes'
            end
          end
        end
        context 'with product on associated session' do
          context 'with session with_future_start_date_and_future_end_date' do
            let(:program) { create(:program, :published, :unique, account: account)}
            let!(:session) { create(:session, :with_future_start_date_and_end_date, program: program, account: account)}
            let!(:product) { create(:product, item: session, account: account) }
            it 'should return the upcoming cta' do
              subject = ProgramDecorator.new(program)
              cta = subject.program_cta('test-class', 'test-id', {})
              expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
            end
          end
        end
      end
    end
  end
end
