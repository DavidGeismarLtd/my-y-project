require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::ClientService do
  include_context 'rise_up_account_context'

  describe '.call' do
    it 'sets up a new rise_up client', :clean_db do
      expect(LearningManagementSystems::RiseUp::ClientService.call(global_config:)).to be_a_kind_of(RiseUp::Client)
    end
  end
end
