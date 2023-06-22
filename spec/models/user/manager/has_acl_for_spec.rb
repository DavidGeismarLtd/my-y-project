require 'rails_helper'

describe '#has_acl_for' do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) do
    user = build(:user, :manager, account:, access_control_list:)
    user.save(validate: false)
    user
  end
  let(:access_control_list) do
    {
      'resource1' => { 'action1' => true, 'action2' => false },
      'resource2' => { 'action1' => false, 'action2' => true }
    }.to_json
  end

  it 'returns the correct access control value for a resource and action' do
    expect(user.has_acl_for('resource1', 'action1')).to eq true
    expect(user.has_acl_for('resource1', 'action2')).to eq false
    expect(user.has_acl_for('resource2', 'action1')).to eq false
    expect(user.has_acl_for('resource2', 'action2')).to eq true
  end
end
