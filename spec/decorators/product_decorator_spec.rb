require 'rails_helper'
# spec path/to/my_spec.rb -e "focus"
# need to be updated with the latest cart ctas
describe ProductDecorator do
  # before { ActsAsTenant.current_tenant = account }
  # describe '#product_cta' do
  #   let(:account) { create(:account, :with_global_config, :with_active_premium_plan, subdomain: 'test-program') }
  #   let(:program) {create(:three_sixty_learning_program, account: account)}
  #   context 'published' do
  #     context 'with no direct product and no session with product' do
  #       let(:product) { create(:product, :published, learning_item: program, account: account) }
  #       it 'should return the upcoming cta' do
  #         subject = ProductDecorator.new(product)
  #         cta = subject.program_cta('test-class', 'test-id', {})
  #         expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
  #       end
  #     end
  #     context 'and selectable' do
  #       context 'with no product' do
  #         let(:product) { create(:product, :published, :selectable, learning_item: program, account: account) }
  #         it 'should return the upcoming cta' do
  #           subject = ProductDecorator.new(program)
  #           cta = subject.program_cta('test-class', 'test-id', {})
  #           expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
  #         end
  #       end
  #
  #       context 'with direct product' do
  #         context 'with no session with future end date' do
  #           let(:program) { create(:three_sixty_learning_program, :published, :selectable, account: account) }
  #           let!(:product) { create(:product, item: program, account: account) }
  #           it 'should return the upcoming cta' do
  #             subject = ProductDecorator.new(program)
  #             cta = subject.program_cta('test-class', 'test-id', {})
  #             expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
  #           end
  #         end
  #       end
  #
  #       context 'with no direct product' do
  #         context 'with session with future start_date and end_date' do
  #           let(:program) { create(:three_sixty_learning_program, :published, :selectable, account: account) }
  #           let!(:session) do
  #             create(:three_sixty_learning_session, :with_future_start_date_and_end_date, program: program, account: account)
  #           end
  #           let!(:product) { create(:product, item: session, account: account) }
  #
  #           xit 'should return the selectable cta' do
  #             subject = ProductDecorator.new(program)
  #             cta = subject.program_cta('test-class', 'test-id', {})
  #             expect(cta).to have_text(I18n.t('views.programs.show.session_selectable_cta'))
  #           end
  #         end
  #
  #         context 'with session with passed start_date and future end_date' do
  #           let(:program) { create(:three_sixty_learning_program, :published, :selectable, account: account) }
  #           let!(:session) do
  #             create(:three_sixty_learning_session, :with_passed_start_date_and_future_end_date, program: program, account: account)
  #           end
  #           let!(:product) { create(:product, item: session, account: account) }
  #           xit 'should return the selectable cta' do
  #             subject = ProductDecorator.new(program)
  #             cta = subject.program_cta('test-class', 'test-id', {})
  #             expect(cta).to have_text(I18n.t('views.programs.show.session_selectable_cta'))
  #           end
  #         end
  #
  #         context 'with session with passed start_date and end_date' do
  #           let(:program) { create(:three_sixty_learning_program, :published, :selectable, account: account) }
  #           let!(:session) { create(:three_sixty_learning_session, :passed, program: program, account: account) }
  #           let!(:product) { create(:product, item: session, account: account) }
  #           it 'should return the upcoming cta' do
  #             subject = ProductDecorator.new(program)
  #             cta = subject.program_cta('test-class', 'test-id', {})
  #             expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
  #           end
  #         end
  #       end
  #     end
  #
  #     context 'unique' do
  #       context 'with no product' do
  #         let(:program) { create(:three_sixty_learning_program, :published, :unique, account: account) }
  #         it 'should return the upcoming cta' do
  #           subject = ProductDecorator.new(program)
  #           cta = subject.program_cta('test-class', 'test-id', {})
  #           expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
  #         end
  #       end
  #       context 'with direct product' do
  #         context 'with session with_passed_start_date_and_future_end_date' do
  #           let(:program) { create(:three_sixty_learning_program, :published, :unique, account: account) }
  #           let!(:session) do
  #             create(:three_sixty_learning_session, :with_passed_start_date_and_future_end_date, program: program, account: account)
  #           end
  #           let!(:product) { create(:product, item: program, account: account) }
  #           it 'should return the buy cta' do
  #             subject = ProductDecorator.new(program)
  #             cta = subject.program_cta('test-class', 'test-id', {})
  #             expect(cta).to have_text(I18n.t('views.programs.show.buy_now_cta'))
  #           end
  #         end
  #         context 'with session with_future_start_date_and_future_end_date' do
  #           let(:program) { create(:three_sixty_learning_program, :published, :unique, account: account) }
  #           let!(:session) do
  #             create(:three_sixty_learning_session, :with_future_start_date_and_end_date, program: program, account: account)
  #           end
  #           let!(:product) { create(:product, item: program, account: account) }
  #           let(:subject) { ProductDecorator.new(program) }
  #           let(:cta) { subject.program_cta('test-class', 'test-id', {}) }
  #
  #           describe 'should return the buy cta' do
  #             it 'should have the buy cta text' do
  #               expect(cta).to have_text(I18n.t('views.programs.show.buy_now_cta'))
  #             end
  #
  #             it 'should have ther right attributes'
  #           end
  #         end
  #       end
  #       context 'with product on associated session' do
  #         context 'with session with_future_start_date_and_future_end_date' do
  #           let(:program) { create(:three_sixty_learning_program, :published, :unique, account: account) }
  #           let!(:session) do
  #             create(:three_sixty_learning_session, :with_future_start_date_and_end_date, program: program, account: account)
  #           end
  #           let!(:product) { create(:product, item: session, account: account) }
  #           it 'should return the upcoming cta' do
  #             subject = ProductDecorator.new(program)
  #             cta = subject.program_cta('test-class', 'test-id', {})
  #             expect(cta).to have_text(I18n.t('views.programs.upcoming_tag'))
  #           end
  #         end
  #       end
  #     end
  #   end
  # end
end
