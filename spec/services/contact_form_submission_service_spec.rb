require 'rails_helper'

RSpec.describe ContactFormSubmissionService, vcr: { record: :new_episodes } do
  describe '.perform' do
    subject do
      ContactFormSubmissionService.perform(cbfs)
    end

    context 'when the prospect is a company' do
      let(:cbfs) { build(:contact_form_submission, :with_company) }

      it 'creates an opportunity in db' do
        expect_to_create_a_new_opportunity_in_db
      end

      it 'creates an opportunity on Sellsy' do
        expect_to_create_an_opportunity_on_sellsy
      end

      it 'creates a prospect in db' do
        expect_to_create_a_new_prospect_in_db
      end

      it 'creates a prospect on Sellsy' do
        expect_to_create_a_new_prospect_on_sellsy
      end
    end

    context 'when the prospect is a person' do
      let(:cbfs) { build(:contact_form_submission) }

      context 'and the prospect already exists' do
        let!(:prospect) { create(:prospect) }
        let(:cbfs) { build(:contact_form_submission, email: prospect.contact_email) }

        it 'creates opportunity in db' do
          expect_to_create_a_new_opportunity_in_db
        end

        it 'creates an opportunity on Sellsy' do
          expect_to_create_an_opportunity_on_sellsy
        end

        it 'does not create a prospect in db' do
          expect_not_to_create_a_prospect_in_db
        end

        it 'does not create a prospect on sellsy' do
          expect_not_to_create_a_prospect_on_sellsy
        end
      end

      context 'and the prospect does not exist yet' do
        it 'creates an opportunity in db' do
          expect_to_create_a_new_opportunity_in_db
        end

        it 'creates an opportunity on Sellsy' do
          expect_to_create_an_opportunity_on_sellsy
        end

        it 'creates a prospect in db' do
          expect_to_create_a_new_prospect_in_db
        end

        it 'creates a prospect on Sellsy' do
          expect_to_create_a_new_prospect_on_sellsy
        end
      end
    end

    def expect_to_create_a_new_opportunity_in_db
      expect { subject }.to change { Opportunity.count } .from(0).to(1)
    end

    def expect_to_create_a_new_prospect_in_db
      expect { subject }.to change { Prospect.count }.from(0).to(1)
      expect(Prospect.last.sellsy_prospect_id).to(be_a(String))
      expect(Prospect.last.sellsy_prospect_id).not_to eq ''
    end

    def expect_not_to_create_a_prospect_in_db
      expect { subject }.not_to change { Prospect.count }
      expect(Prospect.last.sellsy_prospect_id).to eq '28473047'
    end

    def expect_to_create_an_opportunity_on_sellsy
      expect(Opportunity).to receive(:send_request).and_call_original.twice
      subject
    end

    def expect_to_create_a_new_prospect_on_sellsy
      expect(Prospect).to receive(:send_request).and_call_original
      subject
    end

    def expect_not_to_create_a_prospect_on_sellsy
      expect(Prospect).not_to receive(:send_request).and_call_original
      subject
    end
  end
end
