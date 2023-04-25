require 'rails_helper'

RSpec.shared_context 'with_pages_context', shared_context: :metadata do
  before do
    create_page('all', account)
    create_page('catalogue', account)
    create_page('thank_you', account)
  end
end
