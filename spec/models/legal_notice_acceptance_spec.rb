require 'rails_helper'

RSpec.describe LegalNoticeAcceptance, type: :model do
  it { should belong_to(:user) }
end
