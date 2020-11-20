# frozen_string_literal: true

require 'rails_helper'
describe SingleSignOn::RedirectService do
  context 'when the resource has no registrations and is not an admin' do
    let(:resource) { build(:user, admin: false) }
    it 'raise an UnauthorizedRessource - bad user' do
      expect {
        described_class.redirect_url(resource, 'origin')
      }.to raise_error SingleSignOn::UnauthorizedRessource, 'bad user'
    end
  end
  context 'when the resource is ok but the origin is not 360' do
    let(:resource) { build(:user, :admin) }
    it 'raise an UnauthorizedRessource - bad origin' do
      expect {
        described_class.redirect_url(resource, 'origin')
      }.to raise_error SingleSignOn::UnauthorizedRessource, 'bad origin'
    end
  end

  context 'when the origin is 360 learning' do
    context 'when the resource is an admin' do
      let(:resource) { build(:user, :admin) }
      it 'returns a redirect url with a jwt token and the company id' do
        expect(
          described_class.redirect_url(resource, ENV['LMS_BASE_URL'])
        ).to start_with "#{ENV['LMS_BASE_URL']}?company=#{ENV['LEARNING_COMPANY_ID']}&jwt="
      end
    end

    context 'when the resource is has registrations' do
      let(:resource) { build(:user, :with_registrations) }
      it 'returns a redirect url with a jwt token and the company id' do
        expect(
          described_class.redirect_url(resource, ENV['LMS_BASE_URL'])
        ).to start_with "#{ENV['LMS_BASE_URL']}?company=#{ENV['LEARNING_COMPANY_ID']}&jwt="
      end
    end
  end
end
