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

  context 'with publication_status false in fr and en' do
    let(:publication_status) { { fr: false, en: false } }

    context 'with short_description_en present' do
      let(:short_description_en) { 'hello' }

      context 'with short_description present' do
        let(:short_description_fr) { 'bonjour' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description blank' do
        let(:short_description_fr) { '' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description nil' do
        let(:short_description_fr) { nil }
        it('must be valid') { expect(product).to be_valid }
      end
    end

    context 'with short_description_en blank' do
      let(:short_description_en) { nil }

      context 'with short_description present' do
        let(:short_description_fr) { 'bonjour' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description blank' do
        let(:short_description_fr) { '' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description nil' do
        let(:short_description_fr) { nil }
        it('must be valid') { expect(product).to be_valid }
      end
    end

    context 'with short_description_fr present' do
      let(:short_description_fr) { 'bonjour' }
      context 'with short_description present' do
        let(:short_description_en) { 'hello' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description blank' do
        let(:short_description_en) { '' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description nil' do
        let(:short_description_en) { nil }
        it('must be valid') { expect(product).to be_valid }
      end
    end

    context 'with short_description_fr blank' do
      let(:short_description_fr) { nil }
      context 'with short_description present' do
        let(:short_description_en) { 'hello' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description blank' do
        let(:short_description_en) { '' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description nil' do
        let(:short_description_en) { nil }
        it('must be valid') { expect(product).to be_valid }
      end
    end
  end

  context 'with publication_status == published in fr and en' do
    let(:publication_status) { { fr: true, en: true } }

    context 'with short_description_en present' do
      let(:short_description_en) { 'hello' }
      context 'with short_description_fr present' do
        let(:short_description_fr) { 'bonjour' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description_fr blank' do
        let(:short_description_fr) { '' }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end

      context 'with short_description_fr nil' do
        let(:short_description_fr) { nil }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end
    end

    context 'with short_description_en blank' do
      let(:short_description_en) { nil }
      context 'with short_description_fr present' do
        let(:short_description_fr) { 'bonjour' }
        it('must NOT bevalid') { expect(product).not_to be_valid }
      end

      context 'with short_description_fr blank' do
        let(:short_description_fr) { '' }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end

      context 'with short_description_fr nil' do
        let(:short_description_fr) { nil }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end
    end

    context 'with short_description_fr present' do
      let(:short_description_fr) { 'bonjour' }
      context 'with short_description present' do
        let(:short_description_en) { 'hello' }
        it('must be valid') { expect(product).to be_valid }
      end

      context 'with short_description blank' do
        let(:short_description_en) { '' }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end

      context 'with short_description nil' do
        let(:short_description_en) { nil }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end
    end

    context 'with short_description_fr blank' do
      let(:short_description_fr) { nil }
      context 'with short_description present' do
        let(:short_description_en) { 'hello' }
        it('must be valid') { expect(product).not_to be_valid }
      end

      context 'with short_description blank' do
        let(:short_description_en) { '' }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end

      context 'with short_description nil' do
        let(:short_description_en) { nil }
        it('must NOT be valid') { expect(product).not_to be_valid }
      end
    end
  end
end
