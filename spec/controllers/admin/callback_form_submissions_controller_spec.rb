require 'rails_helper'

RSpec.describe Admin::CallbackFormSubmissionsController, type: :controller, vcr: { record: :new_episodes } do
  describe '#create' do
    let(:account) do
      create(
        :account,
        :with_active_premium_plan,
        :with_shop,
        :with_global_config
      )
    end

    let(:author) do
      create(
        :author,
        account: account
      )
    end
    let(:program) do
      create(
        :program,
        account: account,
        author: author
      )
    end

    let(:subject) do
      post :create, params: params
    end

    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      create_page('all', account)
      ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    end

    context 'with valid params' do
      let(:params) do
        {
          callback_form_submission: {
            first_name: 'toto',
            last_name: 'toto',
            email: 'toto@toto.com',
            message: 'toto',
            program_id: program.id
          }
        }
      end
      it 'creates a ticket' do
        expect { subject }.to change(Ticket, :count).by(1)
      end

      it 'shows success message' do
        subject
        expect(flash[:success]).to eq 'Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement'
      end

      it 'redirects to the program page' do
        expect(subject).to redirect_to(program_path(program.id))
      end
    end
    context 'with invalid params' do
      let(:params) do
        {
          callback_form_submission: {
            first_name: 'toto',
            last_name: 'toto',
            message: 'toto',
            phone_number: '0612345678',
            program_id: program.id
          }
        }
      end
      it 'shows error message' do
        subject
        expect(flash[:error]).to eq 'Email doit être rempli(e)'
      end
      it 'renders program#show' do
        expect(subject).to render_template('programs/show')
      end
    end
  end
end
