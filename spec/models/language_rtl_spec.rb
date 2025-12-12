require 'rails_helper'

RSpec.describe Language, type: :model do
  describe 'RTL support' do
    let!(:arabic) { Language.create!(code: 'ar', name: 'Arabic', rtl: true) }
    let!(:arabic_sa) { Language.create!(code: 'ar-SA', name: 'Arabic (Saudi Arabia)', rtl: true) }
    let!(:english) { Language.create!(code: 'en', name: 'English', rtl: false) }
    let!(:french) { Language.create!(code: 'fr', name: 'French', rtl: false) }

    context 'Arabic languages' do
      it 'marks Arabic as RTL' do
        expect(arabic.rtl?).to be true
        expect(arabic.text_direction).to eq 'rtl'
      end

      it 'marks Arabic Saudi as RTL' do
        expect(arabic_sa.rtl?).to be true
        expect(arabic_sa.text_direction).to eq 'rtl'
      end
    end

    context 'LTR languages' do
      it 'marks English as LTR' do
        expect(english.rtl?).to be false
        expect(english.text_direction).to eq 'ltr'
      end

      it 'marks French as LTR' do
        expect(french.rtl?).to be false
        expect(french.text_direction).to eq 'ltr'
      end
    end

    describe '.rtl_languages scope' do
      it 'returns only RTL languages' do
        rtl_languages = Language.rtl_languages
        rtl_codes = rtl_languages.pluck(:code)

        # Should include Arabic languages
        expect(rtl_codes).to include('ar')
        expect(rtl_codes).to include('ar-SA')

        # Should not include LTR languages
        expect(rtl_codes).not_to include('en')
        expect(rtl_codes).not_to include('fr')
      end
    end
  end
end
