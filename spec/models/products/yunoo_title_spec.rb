require 'rails_helper'

RSpec.describe 'Product yunoo_title', type: :model do
  let(:global_config) do
    create(:global_config).tap do |global_config|
      global_config.languages << create(:language, code: 'fr', name: 'French')
      global_config.languages << create(:language, code: 'en', name: 'English')
      global_config.save
    end
  end
  let!(:account) { create(:account, global_config: global_config, subdomain: 'test-program') }
  let(:translatables_in_locales_without_language) { { yunoo_title_de: nil } }
  let(:other_validated_translatables) do
    {
      headline_fr: 'str',
      headline_en: 'str',
      short_description_fr: 'str',
      short_description_en: 'str',
      description_fr: 'str',
      description_en: 'str'
    }
  end

  let(:product) do
    build(:product,
          :with_program,
          {
            account: account,
            publication_status: publication_status,
            yunoo_title_en: yunoo_title_en,
            yunoo_title_fr: yunoo_title_fr

          }
          .merge(translatables_in_locales_without_language)
          .merge(other_validated_translatables))
  end

  context 'with publication_status == draft' do
    let(:publication_status) { 'draft' }

    context 'in :fr' do
      context 'with yunoo_title_en present' do
        let(:yunoo_title_en) { 'hello' }

        context 'with yunoo_title present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with yunoo_title blank' do
          let(:yunoo_title_fr) { '' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with yunoo_title nil' do
          let(:yunoo_title_fr) { nil }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end
      end

      context 'with yunoo_title_en blank' do
        let(:yunoo_title_en) { nil }

        context 'with yunoo_title present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with yunoo_title blank' do
          let(:yunoo_title_fr) { '' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with yunoo_title nil' do
          let(:yunoo_title_fr) { nil }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end
      end
    end

    context 'in :en' do
      context 'with yunoo_title_fr present' do
        let(:yunoo_title_fr) { 'bonjour' }
        context 'with yunoo_title present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with yunoo_title blank' do
          let(:yunoo_title_en) { '' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with yunoo_title nil' do
          let(:yunoo_title_en) { nil }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end
      end

      context 'with yunoo_title_fr blank' do
        let(:yunoo_title_fr) { nil }
        context 'with yunoo_title present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with yunoo_title blank' do
          let(:yunoo_title_en) { '' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with yunoo_title nil' do
          let(:yunoo_title_en) { nil }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end
      end
    end
  end

  context 'with publication_status == published' do
    let(:publication_status) { 'published' }

    context 'in :fr' do
      context 'with yunoo_title_en present' do
        let(:yunoo_title_en) { 'hello' }
        context 'with yunoo_title_fr present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with yunoo_title_fr blank' do
          let(:yunoo_title_fr) { '' }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with yunoo_title_fr nil' do
          let(:yunoo_title_fr) { nil }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end
      end

      context 'with yunoo_title_en blank' do
        let(:yunoo_title_en) { nil }
        context 'with yunoo_title_fr present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with yunoo_title_fr blank' do
          let(:yunoo_title_fr) { '' }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with yunoo_title_fr nil' do
          let(:yunoo_title_fr) { nil }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end
      end
    end

    context 'in :en' do
      context 'with yunoo_title_fr present' do
        let(:yunoo_title_fr) { 'bonjour' }
        context 'with yunoo_title present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with yunoo_title blank' do
          let(:yunoo_title_en) { '' }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end

        context 'with yunoo_title nil' do
          let(:yunoo_title_en) { nil }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end
      end

      context 'with yunoo_title_fr blank' do
        let(:yunoo_title_fr) { nil }
        context 'with yunoo_title present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with yunoo_title blank' do
          let(:yunoo_title_en) { '' }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end

        context 'with yunoo_title nil' do
          let(:yunoo_title_en) { nil }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end
      end
    end
  end
end
