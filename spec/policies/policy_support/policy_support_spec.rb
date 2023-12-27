require 'rails_helper'

class DummyPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end
end

RSpec.describe DummyPolicy do
  include_context 'policy spec setup'

  before do
    # Mocking ActsAsTenant.current_tenant if necessary
    # ActsAsTenant.current_tenant = create(:account)
  end

  describe '#enterprise_features_activated_for_tenant' do
    # Tests for enterprise_features_activated_for_tenant
  end

  describe '#requested_resource' do
    # Tests for requested_resource
  end
end
