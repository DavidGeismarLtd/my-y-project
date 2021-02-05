require 'rails_helper'

RSpec.describe CallbackFormSubmissionsController, type: :controller, vcr: { record: :new_episodes } do
  describe '.create' do
    let(:program) { create(:program) }
    context 'on failure' do
      it 'notifies Sentry' do
        allow(CallbackFormSubmissionService).to receive(:perform).and_raise
        expect(Sentry).to receive(:capture_exception).once
        post :create, params: {
          callback_form_submission: {
            first_name: 'toto',
            last_name: 'toto',
            email: 'toto@toto.com',
            message: 'toto',
            phone_number: '0612345678',
            program_id: program.id,
            company_name: 'Company Name',
            required_expertise: 'administrative'
          }
        }
        expect(flash[:error]).to eq "Votre message n'a pas pu être envoyé."
      end
    end

    context 'on success' do
      it 'redirects to home page' do
        active_product = double(price_in_euros: 4500)
        allow(program).to receive(:active_product).and_return(active_product)
        allow(Program).to receive(:find).and_return(program)
        post :create, params: {
          callback_form_submission: {
            first_name: 'toto',
            last_name: 'toto',
            email: 'toto@toto.com',
            message: 'toto',
            phone_number: '0612345678',
            program_id: program.id,
            company_name: 'Company Name',
            required_expertise: 'administrative'
          }
        }
        expect(flash[:success]).to eq 'Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement'
      end
    end
  end
end
