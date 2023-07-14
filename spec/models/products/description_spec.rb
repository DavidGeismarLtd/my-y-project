require 'rails_helper'

RSpec.describe 'Product description', type: :model do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur,
      :with_default_language_fr,
      :with_en_language
    )
  end

  let(:product) do
    build(
      :product,
      account:,
      publication_status:,
      description_en:,
      description_fr:
    )
  end

  context 'with publication_status == draft' do
    let(:publication_status) { { fr: false, en: false } }

    context 'in :fr' do
      before do
        I18n.locale = :fr
      end
      context 'with description_en present' do
        let(:description_en) { 'hello' }

        context 'with description_fr present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_fr blank' do
          let(:description_fr) { '' }
          it('must be invalid') do
            expect(product).to be_valid
          end
        end

        context 'with description nil' do
          let(:description_fr) { nil }
          it('must be invalid') { expect(product).to be_valid }
        end
      end

      context 'with description_en blank' do
        let(:description_en) { nil }

        context 'with description_fr present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_fr blank' do
          let(:description_fr) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_fr nil' do
          let(:description_fr) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end
    end

    context 'in :en' do
      before do
        I18n.locale = :en
      end
      context 'with description_fr present' do
        let(:description_fr) { 'bonjour' }
        context 'with description present' do
          let(:description_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_en blank' do
          let(:description_en) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_en nil' do
          let(:description_en) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end

      context 'with description_fr blank' do
        let(:description_fr) { nil }
        context 'with description_en present' do
          let(:description_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_en blank' do
          let(:description_en) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_en nil' do
          let(:description_en) { nil }

          it('must be valid') { expect(product).to be_valid }
        end
      end
    end
  end

  context 'with publication_status == published' do
    let(:publication_status) { { fr: true, en: false } }

    context 'in :fr' do
      before do
        I18n.locale = 'fr'
      end
      context 'with description_en present' do
        let(:description_en) { 'hello' }
        context 'with description_fr present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_fr blank' do
          let(:description_fr) { '' }
          it('must NOT be valid') { expect(product).to be_invalid }
        end

        context 'with description_fr nil' do
          let(:description_fr) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end

      context 'with description_en blank' do
        let(:description_en) { nil }
        context 'with description_fr present' do
          let(:description_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_fr blank' do
          let(:description_fr) { '' }
          it('must NOT be valid') { expect(product).to be_invalid }
        end

        context 'with description_fr nil' do
          let(:description_fr) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end
    end

    context 'in :en' do
      let(:publication_status) { { fr: true, en: true } }
      before do
        I18n.locale = 'en'
      end
      context 'with description_fr present' do
        let(:description_fr) { 'bonjour' }
        context 'with description present' do
          let(:description_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_en blank' do
          let(:description_en) { '' }
          it('must NOT be valid') { expect(product).to be_invalid }
        end

        context 'with description_en nil' do
          let(:description_en) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end

      context 'with description_fr blank' do
        let(:description_fr) { nil }
        context 'with description_en present' do
          let(:description_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with description_en blank' do
          let(:description_en) { '' }
          it('must NOT be valid') do
            expect(product).to be_invalid
          end
        end

        context 'with description_en nil' do
          let(:description_en) { nil }
          it('must NOT be valid') { expect(product).to be_invalid }
        end
      end
    end
  end
end
