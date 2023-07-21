require 'rails_helper'

RSpec.describe PresenceInLocaleValidator do
  class FakeProduct
    extend Mobility
    include ActiveModel::Model
    include ActiveModel::Validations
    attr_accessor :title, :title_fr, :title_en, :published

    validates :title, presence_in_locale: { scope: :published }
  end

  context 'only published in fr' do
    let(:product) { FakeProduct.new(title_fr: 'My product name', published: { fr: true, en: false }) }
    subject { product.valid? }
    it { is_expected.to be true }
    context 'but blank title in fr' do
      let(:product) { FakeProduct.new(title_fr: '', published: { fr: true, en: false }) }
      subject { product.valid? }
      it { is_expected.to be false }
    end
  end
end
