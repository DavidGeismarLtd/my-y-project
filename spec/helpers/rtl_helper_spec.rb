require 'rails_helper'

RSpec.describe RtlHelper, type: :helper do
  include ApplicationHelper

  let!(:arabic) { Language.create!(code: 'ar', name: 'Arabic', rtl: true) }
  let!(:english) { Language.create!(code: 'en', name: 'English', rtl: false) }

  describe '#current_language_rtl?' do
    context 'when current language is Arabic' do
      before { I18n.locale = :ar }

      it 'returns true' do
        expect(helper.current_language_rtl?).to be true
      end
    end

    context 'when current language is English' do
      before { I18n.locale = :en }

      it 'returns false' do
        expect(helper.current_language_rtl?).to be false
      end
    end
  end

  describe '#text_direction' do
    context 'when current language is Arabic' do
      before { I18n.locale = :ar }

      it 'returns rtl' do
        expect(helper.text_direction).to eq 'rtl'
      end
    end

    context 'when current language is English' do
      before { I18n.locale = :en }

      it 'returns ltr' do
        expect(helper.text_direction).to eq 'ltr'
      end
    end
  end

  describe '#html_dir_attribute' do
    context 'when current language is Arabic' do
      before { I18n.locale = :ar }

      it 'returns correct HTML attribute for RTL' do
        expect(helper.html_dir_attribute).to eq('dir="rtl"')
      end
    end

    context 'when current language is English' do
      before { I18n.locale = :en }

      it 'returns correct HTML attribute for LTR' do
        expect(helper.html_dir_attribute).to eq('dir="ltr"')
      end
    end
  end



  describe '#direction_aware_class' do
    context 'when current language is Arabic' do
      before { I18n.locale = :ar }

      it 'returns RTL class' do
        expect(helper.direction_aware_class('text-left', 'text-right')).to eq 'text-right'
      end
    end

    context 'when current language is English' do
      before { I18n.locale = :en }

      it 'returns LTR class' do
        expect(helper.direction_aware_class('text-left', 'text-right')).to eq 'text-left'
      end
    end
  end

  describe '#direction_aware_margin_class' do
    context 'when current language is Arabic' do
      before { I18n.locale = :ar }

      it 'converts ml to mr' do
        expect(helper.direction_aware_margin_class('ml-4')).to eq 'mr-4'
      end

      it 'converts mr to ml' do
        expect(helper.direction_aware_margin_class('mr-4')).to eq 'ml-4'
      end
    end

    context 'when current language is English' do
      before { I18n.locale = :en }

      it 'keeps class unchanged' do
        expect(helper.direction_aware_margin_class('ml-4')).to eq 'ml-4'
      end
    end
  end
end
