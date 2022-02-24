RSpec.describe User do
  before { I18n.locale = :en }
  let!(:account) { create(:account, :with_global_config) }
  let!(:user) do
    FactoryBot.create(:user, account: account)
  end

  it 'validates emails', wip: true do
    expect do
      user.update(email: 'admin@admin')
    end.to change { user.valid? }.to(false).from(true)

    expect(user.errors[:email]).to be_present

    user.reload
    expect(user.email).to_not eq('admin@admin')
  end
end
