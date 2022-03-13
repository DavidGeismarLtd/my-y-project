require 'rails_helper'

RSpec.describe DatalayerSupport do
  subject do
    Object.new.extend(DatalayerSupport).send(:datalayer_actions_payload)
    Class.new.include(DatalayerSupport).send(:datalayer_actions_payload)

    binding.pry
  end

  describe '#set_datalayer', wip: true do
    it 'works' do
      binding.pry
    end
  end
end
