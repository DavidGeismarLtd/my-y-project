require "rails_helper"

RSpec.describe ContactFormSubmissionMailer, type: :mailer do
  let(:submission) { create(:contact_form_submission)  }
  describe "confirm" do
    let(:mail) { ContactFormSubmissionMailer.confirm(submission) }

    it "renders the correct headers" do
      expect(mail.subject).to eq("Votre message à bien été envoyé à ZeDental")
      expect(mail.to).to eq(["elon@musk.com"])
      expect(mail.from).to eq(["contact@zedental.com"])
    end
  end

  describe "notify" do
    let(:mail) { ContactFormSubmissionMailer.notify(submission) }

    it "renders the correct headers" do
      expect(mail.subject).to eq("Nouveau message de contact de Elon Musk")
      expect(mail.to).to eq(["contact@zedental.com"])
      expect(mail.from).to eq(["contact@zedental.com"])
    end
  end
end
