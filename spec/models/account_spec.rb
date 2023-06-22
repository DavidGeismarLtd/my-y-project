require 'rails_helper'

RSpec.describe Account, type: :model do
  it 'should persist an account in DB' do
    expect { create(:account) }.to change { Account.count }.by(1)
  end

  context 'Given the account owns a Maglev site' do
    let(:account) { create(:account) }
    let!(:maglev_site) { create(:maglev_site, siteable: account) }

    context 'Given the acocunt subdomain changed' do
      subject { account.update(subdomain: 'awesome') }

      it 'should change the domain of the Maglev site' do
        expect { subject }.to change { maglev_site.reload.domain }.to('awesome.lvh.me')
      end
    end
  end
end
