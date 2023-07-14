require 'rails_helper'

RSpec.describe 'Product yunoo_title', type: :model do
  let!(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :with_en_language)
  end
  let(:product) do
    build(:product,
          account:,
          publication_status:,
          yunoo_title_en:,
          yunoo_title_fr:)
  end

  context 'with publication_status == draft' do
    let(:publication_status) { { fr: false, en: false } }

    context 'in :fr' do
      before do
        I18n.locale = :fr
      end
      context 'with yunoo_title_en present' do
        let(:yunoo_title_en) { 'hello' }

        context 'with yunoo_title_fr present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_fr blank' do
          let(:yunoo_title_fr) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_fr nil' do
          let(:yunoo_title_fr) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end

      context 'with yunoo_title_en blank' do
        let(:yunoo_title_en) { nil }

        context 'with yunoo_title_fr present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_fr blank' do
          let(:yunoo_title_fr) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_fr nil' do
          let(:yunoo_title_fr) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end
    end

    context 'in :en' do
      before do
        I18n.locale = :en
      end
      context 'with yunoo_title_fr present' do
        let(:yunoo_title_fr) { 'bonjour' }
        context 'with yunoo_title_en present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_en blank' do
          let(:yunoo_title_en) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_en nil' do
          let(:yunoo_title_en) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end

      context 'with yunoo_title_fr blank' do
        let(:yunoo_title_fr) { nil }
        context 'with yunoo_title_en present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_en blank' do
          let(:yunoo_title_en) { '' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_en nil' do
          let(:yunoo_title_en) { nil }
          it('must be valid') { expect(product).to be_valid }
        end
      end
    end
  end

  context 'with publication_status == published' do
    let(:publication_status) { { fr: true, en: true } }

    context 'in :fr' do
      before do
        I18n.locale = :fr
      end
      context 'with yunoo_title_en present' do
        let(:yunoo_title_en) { 'hello' }
        context 'with yunoo_title_fr present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_fr blank' do
          let(:yunoo_title_fr) { '' }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end

        context 'with yunoo_title_fr nil' do
          let(:yunoo_title_fr) { nil }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end
      end

      context 'with yunoo_title_en blank' do
        let(:yunoo_title_en) { nil }
        context 'with yunoo_title_fr present' do
          let(:yunoo_title_fr) { 'bonjour' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_fr blank' do
          let(:yunoo_title_fr) { '' }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end

        context 'with yunoo_title_fr nil' do
          let(:yunoo_title_fr) { nil }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end
      end
    end

    context 'in :en' do
      before do
        I18n.locale = :en
      end
      context 'with yunoo_title_fr present' do
        let(:yunoo_title_fr) { 'bonjour' }
        context 'with yunoo_title_en present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_en blank' do
          let(:yunoo_title_en) { '' }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end

        context 'with yunoo_title_en nil' do
          let(:yunoo_title_en) { nil }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end
      end

      context 'with yunoo_title_fr blank' do
        let(:yunoo_title_fr) { nil }
        context 'with yunoo_title_en present' do
          let(:yunoo_title_en) { 'hello' }
          it('must be valid') { expect(product).to be_valid }
        end

        context 'with yunoo_title_en blank' do
          let(:yunoo_title_en) { '' }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end

        context 'with yunoo_title_en nil' do
          let(:yunoo_title_en) { nil }
          it('must NOT be valid') { expect(product).not_to be_valid }
        end
      end
    end
  end
end
