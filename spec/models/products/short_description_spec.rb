require 'rails_helper'

RSpec.describe 'Product description', type: :model do
  let(:global_config) do
    create(:global_config).tap do |global_config|
      global_config.languages << create(:language, code: 'fr', name: 'French')
      global_config.languages << create(:language, code: 'en', name: 'English')
      global_config.save
    end
  end
  let!(:account) { create(:account, global_config: global_config, subdomain: 'test-program') }
  let(:translatables_in_locales_without_language) { { description_de: nil } }
  let(:other_validated_translatables) do
    {
      headline_fr: 'str',
      headline_en: 'str',
      yunoo_title_fr: 'str',
      yunoo_title_en: 'str',
      short_description_fr: 'str',
      short_description_en: 'str'
    }
  end

  let(:product) do
    build(:product,
          :with_program,
          {
            account: account,
            publication_status: publication_status,
            description_en: description_en,
            description_fr: description_fr

          }
          .merge(translatables_in_locales_without_language)
          .merge(other_validated_translatables))
  end

  context 'with publication_status == draft' do
    let(:publication_status) { 'draft' }

    context 'in :fr' do
      context 'with description_en present' do
        let(:description_en) { 'hello' }

        context 'with description present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with description blank' do
          let(:description_fr) { '' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with description nil' do
          let(:description_fr) { nil }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end
      end

      context 'with description_en blank' do
        let(:description_en) { nil }

        context 'with description present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with description blank' do
          let(:description_fr) { '' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with description nil' do
          let(:description_fr) { nil }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end
      end
    end

    context 'in :en' do
      context 'with description_fr present' do
        let(:description_fr) { 'bonjour' }
        context 'with description present' do
          let(:description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with description blank' do
          let(:description_en) { '' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with description nil' do
          let(:description_en) { nil }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end
      end

      context 'with description_fr blank' do
        let(:description_fr) { nil }
        context 'with description present' do
          let(:description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with description blank' do
          let(:description_en) { '' }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end

        context 'with description nil' do
          let(:description_en) { nil }
          it('must be valid') { I18n.with_locale(:en) { expect(product).to be_valid } }
        end
      end
    end
  end

  context 'with publication_status == published' do
    let(:publication_status) { 'published' }

    context 'in :fr' do
      context 'with description_en present' do
        let(:description_en) { 'hello' }
        context 'with description_fr present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with description_fr blank' do
          let(:description_fr) { '' }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with description_fr nil' do
          let(:description_fr) { nil }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end
      end

      context 'with description_en blank' do
        let(:description_en) { nil }
        context 'with description_fr present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with description_fr blank' do
          let(:description_fr) { '' }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with description_fr nil' do
          let(:description_fr) { nil }
          it('must NOT be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end
      end
    end

    context 'in :en' do
      context 'with description_fr present' do
        let(:description_fr) { 'bonjour' }
        context 'with description present' do
          let(:description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).to be_valid } }
        end

        context 'with description blank' do
          let(:description_en) { '' }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end

        context 'with description nil' do
          let(:description_en) { nil }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end
      end

      context 'with description_fr blank' do
        let(:description_fr) { nil }
        context 'with description present' do
          let(:description_en) { 'hello' }
          it('must be valid') { I18n.with_locale(:fr) { expect(product).not_to be_valid } }
        end

        context 'with description blank' do
          let(:description_en) { '' }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end

        context 'with description nil' do
          let(:description_en) { nil }
          it('must NOT be valid') { I18n.with_locale(:en) { expect(product).not_to be_valid } }
        end
      end
    end
  end
end
