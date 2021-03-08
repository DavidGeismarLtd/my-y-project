require 'rails_helper'

RSpec.describe ContactFormSubmissionMailer, type: :mailer do
  let(:submission) { build(:contact_form_submission) }
  describe 'confirm' do
    let(:mail) { ContactFormSubmissionMailer.confirm(submission) }

    it 'renders the correct headers' do
      expect(mail.subject).to eq('Votre message à bien été envoyé à ecommerce-premium')
      expect(mail.to).to eq(['elon@musk.com'])
      expect(mail.from).to eq(['contact@ecommerce-premium.com'])
    end
  end

  describe 'notify' do
    let(:mail) { ContactFormSubmissionMailer.notify(submission) }

    it 'renders the correct headers' do
      expect(mail.subject).to eq('Nouveau message de contact de Elon Musk')
      expect(mail.to).to eq(['contact@ecommerce-premium.com'])
      expect(mail.from).to eq(['contact@ecommerce-premium.com'])
    end
  end
end
