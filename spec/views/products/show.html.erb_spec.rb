require 'rails_helper'
require 'spec_helper'

describe 'products/show.html.erb' do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, lms_type:)
  end
  let(:author) do
    create(
      :author,
      account:
    )
  end
  let(:learning_item) { nil }
  let(:sessions_selection_mode) { nil }

  let(:product) do
    create(
      :product,
      acquisition_mode:,
      sessions_selection_mode:,
      default_price_without_tax_cents: '12000',
      price_recurring_interval: 'month',
      learning_item:,
      account:
    )
  end
  before do
    I18n.locale = :fr
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    assign(:ticket, Ticket.new)
    without_partial_double_verification do
      allow(view).to receive(:session).and_return({ "tenant_#{account.id}_currency" => 'EUR' })
      allow(view).to receive(:product).and_return(product)
    end
    render
  end
  context '360Learning' do
    let(:lms_type) { 'three_sixty_learning' }
    context '- One Time payment' do
      let(:acquisition_mode) { 'payment' }
      context '- when learning_item is a program' do
        let(:learning_item) do
          create(
            :three_sixty_learning_program,
            :with_future_start_date_sessions,
            author:,
            account:
          )
        end
        context '- when sessions_selection_mode is display_sessions_with_future_end_date' do
          let(:sessions_selection_mode) { 'display_sessions_with_future_end_date' }
          it 'renders the right ctas and text' do
            expect(rendered).to have_text('CHOISIR UNE SESSION')
          end
          it 'renders the righ price' do
            expect(rendered).to have_text('120')
          end
        end

        context '- when sessions_selection_mode is automatic_earliest_start_date_with_future_end_date' do
          let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
          it 'renders the right ctas and text' do
            expect(rendered).to have_text('Acheter dès maintenant')
            expect(rendered).to have_text('Ajouter au panier')
          end

          it 'renders the righ price' do
            expect(rendered).to have_text('120')
          end
        end
      end

      context '- when learning item is a group' do
        let(:sessions_selection_mode) { nil }
        let(:learning_item) do
          create(
            :three_sixty_learning_group,
            account:
          )
        end
        it 'renders the right ctas and text' do
          expect(rendered).to have_text('Acheter dès maintenant')
          expect(rendered).to have_text('Ajouter au panier')
        end
        it 'renders the righ price' do
          expect(rendered).to have_text('120')
        end
      end
    end

    context '- Subscription' do
      let(:sessions_selection_mode) { nil }
      let(:acquisition_mode) { 'subscription' }
      let(:learning_item) do
        create(
          :three_sixty_learning_group,
          lms_name: 'Group 1',
          account:
        )
      end
      it "renders the session s'abonner cta" do
        expect(rendered).to have_text("S'abonner")
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
        expect(rendered).to have_text('mo.')
      end
    end

    context '- Free product' do
      let(:acquisition_mode) { 'free' }
      context '- when learning item is a program' do
        let(:learning_item) do
          create(
            :three_sixty_learning_program,
            :with_future_start_date_sessions,
            author:,
            account:
          )
        end
        context '- when sessions_selection_mode is display_sessions_with_future_end_date' do
          let(:sessions_selection_mode) { 'display_sessions_with_future_end_date' }
          it 'renders the session display_sessions_with_future_end_date cta' do
            expect(rendered).to have_text('CHOISIR UNE SESSION')
          end

          it 'renders the righ price' do
            expect(rendered).to have_text('Gratuit')
          end
        end
        context '- when sessions_selection_mode is automatic_earliest_start_date_with_future_end_date mode' do
          let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }

          it 'renders the right ctas and text' do
            expect(rendered).to have_text("S'inscrire")
          end

          it 'renders the righ price' do
            expect(rendered).to have_text('Gratuit')
          end
        end
      end
      context 'when learning item is a group' do
        let(:sessions_selection_mode) { nil }
        let(:learning_item) do
          create(
            :three_sixty_learning_group,
            account:
          )
        end
        it 'renders the right ctas and text' do
          expect(rendered).to have_text("S'inscrire")
        end

        it 'renders the righ price' do
          expect(rendered).to have_text('Gratuit')
        end
      end
    end
  end

  context 'Moodle' do
    let(:lms_type) { 'moodle' }
    let(:learning_item) { create(:moodle_course, account:) }
    let(:sessions_selection_mode) { nil }
    context 'One time Payment' do
      let(:acquisition_mode) { 'payment' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text('Acheter dès maintenant')
        expect(rendered).to have_text('Ajouter au panier')
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
      end
    end

    context 'Free product' do
      let(:acquisition_mode) { 'free' }

      it 'renders the right ctas and text' do
        expect(rendered).to have_text("S'inscrire")
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('Gratuit')
      end
    end
  end

  context 'Rise Up' do
    let(:lms_type) { 'rise_up' }
    context 'One time Payment' do
      let(:acquisition_mode) { 'payment' }
      context 'rise_up training' do
        let(:learning_item) do
          create(
            :rise_up_training,
            account:
          )
        end
        context 'without session groups' do
          let(:sessions_selection_mode) { nil }
          it 'renders the right ctas and text' do
            expect(rendered).to have_text('Acheter dès maintenant')
            expect(rendered).to have_text('Ajouter au panier')
          end

          it 'renders the righ price' do
            expect(rendered).to have_text('120')
          end
        end

        context 'with session groups' do
          let(:learning_item) do
            create(
              :rise_up_training,
              :with_future_start_date_session_groups,
              account:
            )
          end
          context 'display_sessions_with_future_end_date' do
            let(:sessions_selection_mode) { 'display_sessions_with_future_end_date' }
            it 'renders the session display_sessions_with_future_end_date cta' do
              expect(rendered).to have_text('CHOISIR UNE SESSION')
            end

            it 'renders the righ price' do
              expect(rendered).to have_text('120')
            end
          end

          context 'automatic_earliest_start_date_with_future_end_date' do
            let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
            it 'renders the right ctas and text' do
              expect(rendered).to have_text('Acheter dès maintenant')
              expect(rendered).to have_text('Ajouter au panier')
            end

            it 'renders the righ price' do
              expect(rendered).to have_text('120')
            end
          end
        end
      end

      context 'rise_up group' do
        let(:learning_item) do
          create(
            :rise_up_group,
            account:
          )
        end
        let(:sessions_selection_mode) { nil }
        it 'renders the right ctas and text' do
          expect(rendered).to have_text('Acheter dès maintenant')
          expect(rendered).to have_text('Ajouter au panier')
        end

        it 'renders the righ price' do
          expect(rendered).to have_text('120')
        end
      end
    end

    context 'Free product' do
      let(:acquisition_mode) { 'free' }
      context 'rise_up training' do
        let(:learning_item) do
          create(
            :rise_up_training,
            account:
          )
        end
        context 'without session groups' do
          let(:sessions_selection_mode) { nil }
          it 'renders the right ctas and text' do
            expect(rendered).to have_text("S'inscrire")
          end

          it 'renders the righ price' do
            expect(rendered).to have_text('Gratuit')
          end
        end

        context 'with session groups' do
          let(:learning_item) do
            create(
              :rise_up_training,
              :with_future_start_date_session_groups,
              account:
            )
          end
          context 'display_sessions_with_future_end_date' do
            let(:sessions_selection_mode) { 'display_sessions_with_future_end_date' }
            it 'renders the session display_sessions_with_future_end_date cta' do
              expect(rendered).to have_text('CHOISIR UNE SESSION')
            end

            it 'renders the righ price' do
              expect(rendered).to have_text('Gratuit')
            end
          end

          context 'automatic_earliest_start_date_with_future_end_date' do
            let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
            it 'renders the right ctas and text' do
              expect(rendered).to have_text("S'inscrire")
            end

            it 'renders the righ price' do
              expect(rendered).to have_text('Gratuit')
            end
          end
        end
      end

      context 'rise_up group' do
        let(:learning_item) do
          create(
            :rise_up_group,
            account:
          )
          it 'renders the right ctas and text' do
            expect(rendered).to have_text("S'inscrire")
          end

          it 'renders the righ price' do
            expect(rendered).to have_text('Gratuit')
          end
        end
      end
    end
  end
end
