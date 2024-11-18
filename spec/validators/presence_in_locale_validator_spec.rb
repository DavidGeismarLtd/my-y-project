# spec/validators/presence_in_locale_validator_spec.rb
require 'rails_helper'

RSpec.describe PresenceInLocaleValidator do
  class FakeModel
    extend Mobility
    include ActiveModel::Model
    include ActiveModel::Validations

    attr_accessor :title, :title_en, :title_fr, :published

    validates :title, presence_in_locale: { scope: :published }
  end

  describe 'validations' do
    context 'only published in fr' do
      let(:model) { FakeModel.new(title_fr: 'My product name', published: { fr: true, en: false }) }
      subject { model.valid? }
      it { is_expected.to be true }

      context 'but blank title in fr' do
        let(:model) { FakeModel.new(title_fr: '', published: { fr: true, en: false }) }
        subject { model.valid? }
        it { is_expected.to be false }

        it 'adds an error on title' do
          model.valid?
          expect(model.errors[:title]).to include(I18n.t('errors.messages.blank_in_locale'))
        end
      end
    end

    context 'published in fr and en' do
      let(:model) do
        FakeModel.new(title_fr: 'Nom du produit', title_en: 'Product name', published: { fr: true, en: true })
      end
      subject { model.valid? }
      it { is_expected.to be true }

      context 'but blank title in en' do
        let(:model) { FakeModel.new(title_fr: 'Nom du produit', title_en: '', published: { fr: true, en: true }) }
        subject { model.valid? }
        it { is_expected.to be false }

        it 'adds an error on title' do
          model.valid?
          expect(model.errors[:title]).to include(I18n.t('errors.messages.blank_in_locale'))
        end
      end
    end

    context 'scope is not iterable' do
      let(:model) { FakeModel.new(published: nil) }
      subject { model.valid? }
      it { is_expected.to be false }

      it 'adds an error on title' do
        model.valid?
        expect(model.errors[:title]).to include('scope is not iterable')
      end
    end

    context 'scope includes invalid locale' do
      let(:model) { FakeModel.new(published: { xx: true }) }
      subject { model.valid? }
      it { is_expected.to be false }

      it 'adds an error on title' do
        model.valid?
        expect(model.errors[:title]).to include('iterable includes unprocessable locales')
      end
    end
  end
end
