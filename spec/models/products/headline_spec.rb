require 'rails_helper'

RSpec.describe 'Product headline', type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :with_en_language)
  end

  let(:product) do
    build(
      :product,
      account:,
      publication_status:,
      headline_en:,
      headline_fr:
    )
  end

  context 'with publication_status == draft in fr and en' do
    let(:publication_status) { { fr: false, en: false } }

    context 'in :fr' do
      before do
        I18n.locale = :fr
      end
      context 'with headline_en present' do
        let(:headline_en) { 'hello' }

        context 'with headline_fr present' do
          let(:headline_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_fr blank' do
          let(:headline_fr) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_fr nil' do
          let(:headline_fr) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end

      context 'with headline_en blank' do
        let(:headline_en) { nil }

        context 'with headline_fr present' do
          let(:headline_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_fr blank' do
          let(:headline_fr) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_fr nil' do
          let(:headline_fr) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end
    end

    context 'in :en' do
      before do
        I18n.locale = :en
      end
      context 'with headline_fr present' do
        let(:headline_fr) { 'bonjour' }
        context 'with headline present' do
          let(:headline_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_en blank' do
          let(:headline_en) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_en nil' do
          let(:headline_en) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end

      context 'with headline_fr blank' do
        let(:headline_fr) { nil }
        context 'with headline_en present' do
          let(:headline_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_en blank' do
          let(:headline_en) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_en nil' do
          let(:headline_en) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end
    end
  end

  context 'with publication_status == published' do
    let(:publication_status) { { fr: true, en: true } }

    context 'in :fr' do
      before do
        I18n.locale = 'fr'
      end
      context 'with headline_en present' do
        let(:headline_en) { 'hello' }
        context 'with headline_fr present' do
          let(:headline_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_fr blank' do
          let(:headline_fr) { '' }
          it('must NOT be valid') { expect(product).to be_invalid }
        end

        context 'with headline_fr nil' do
          let(:headline_fr) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end

      context 'with headline_en blank' do
        let(:headline_en) { nil }
        context 'with headline_fr present' do
          let(:headline_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_fr blank' do
          let(:headline_fr) { '' }
          it('must NOT be valid') { expect(product).to be_invalid }
        end

        context 'with headline_fr nil' do
          let(:headline_fr) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end
    end

    context 'in :en' do
      before do
        I18n.locale = 'en'
      end
      context 'with headline_fr present' do
        let(:headline_fr) { 'bonjour' }
        context 'with headline_en present' do
          let(:headline_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_en blank' do
          let(:headline_en) { '' }
          it('must NOT be valid') { expect(product).to be_invalid }
        end

        context 'with headline_en nil' do
          let(:headline_en) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end

      context 'with headline_fr blank' do
        let(:headline_fr) { nil }
        context 'with headline_en present' do
          let(:headline_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with headline_en blank' do
          let(:headline_en) { '' }
          it('must NOT be valid') { expect(product).to be_invalid }
        end

        context 'with headline_en nil' do
          let(:headline_en) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end
    end
  end
end
