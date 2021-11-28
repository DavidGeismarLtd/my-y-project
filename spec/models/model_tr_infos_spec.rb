require 'rails_helper'
# first writte expect
RSpec.describe '.tr_infos', type: :model do
  let(:model_class) do
    Class.new(ApplicationRecord) do
      extend Mobility
      include MonkeyPatchMobility
    end
  end
  context 'When translates from Mobility was called' do
    it 'renders an array of config for the translation attributes' do
      model_class.translates :description, :goals, type: :text
      model_class.translates :headline, type: :string

      expect(model_class.tr_infos).to eq([
                                           { key: :description, type: :text },
                                           { key: :goals, type: :text },
                                           { key: :headline, type: :string }
                                         ])
    end
  end

  context 'When translates from Mobility was not called' do
    it 'renders an array of config for the translation attributes' do
      expect(model_class.tr_infos).to eq([])
    end
  end
end
