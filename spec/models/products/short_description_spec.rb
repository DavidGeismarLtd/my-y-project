require 'rails_helper'

RSpec.describe 'Product short_description', type: :model do
  let!(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur,
      :with_default_language_fr,
      :with_en_language,
      subdomain: 'test-program'
    )
  end
  let(:other_validated_translatables) do
    {
      headline_fr: 'str',
      headline_en: 'str',
      yunoo_title_fr: 'str',
      yunoo_title_en: 'str',
      description_fr: 'str',
      description_en: 'str'
    }
  end

  let(:product) do
    build(:product,
          {
            account:,
            publication_status:,
            short_description_en:,
            short_description_fr:

          }
          # .merge(translatables_in_locales_without_language)
          .merge(other_validated_translatables))
  end

  context 'with publication_status == draft' do
    let(:publication_status) { { fr: false, en: false } }

    context 'in :fr' do
      before do
        I18n.locale = :fr
      end
      context 'with short_description_en present' do
        let(:short_description_en) { 'hello' }

        context 'with short_description present' do
          let(:short_description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with short_description blank' do
          let(:short_description_fr) { '' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with short_description nil' do
          let(:short_description_fr) { nil }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end
      end

      context 'with short_description_en blank' do
        let(:short_description_en) { nil }

        context 'with short_description present' do
          let(:short_description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with short_description blank' do
          let(:short_description_fr) { '' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with short_description nil' do
          let(:short_description_fr) { nil }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end
      end
    end

    context 'in :en' do
      context 'with short_description_fr present' do
        let(:short_description_fr) { 'bonjour' }
        context 'with short_description present' do
          let(:short_description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with short_description blank' do
          let(:short_description_en) { '' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with short_description nil' do
          let(:short_description_en) { nil }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end
      end

      context 'with short_description_fr blank' do
        let(:short_description_fr) { nil }
        context 'with short_description present' do
          let(:short_description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with short_description blank' do
          let(:short_description_en) { '' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with short_description nil' do
          let(:short_description_en) { nil }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end
      end
    end
  end

  context 'with publication_status == published' do
    let(:publication_status) { { fr: true, en: true } }

    context 'in :fr' do
      context 'with short_description_en present' do
        let(:short_description_en) { 'hello' }
        context 'with short_description_fr present' do
          let(:short_description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with short_description_fr blank' do
          let(:short_description_fr) { '' }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with short_description_fr nil' do
          let(:short_description_fr) { nil }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end
      end

      context 'with short_description_en blank' do
        let(:short_description_en) { nil }
        context 'with short_description_fr present' do
          let(:short_description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with short_description_fr blank' do
          let(:short_description_fr) { '' }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with short_description_fr nil' do
          let(:short_description_fr) { nil }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end
      end
    end

    context 'in :en' do
      context 'with short_description_fr present' do
        let(:short_description_fr) { 'bonjour' }
        context 'with short_description present' do
          let(:short_description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with short_description blank' do
          let(:short_description_en) { '' }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end

        context 'with short_description nil' do
          let(:short_description_en) { nil }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end
      end

      context 'with short_description_fr blank' do
        let(:short_description_fr) { nil }
        context 'with short_description present' do
          let(:short_description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with short_description blank' do
          let(:short_description_en) { '' }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end

        context 'with short_description nil' do
          let(:short_description_en) { nil }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end
      end
    end
  end
end
