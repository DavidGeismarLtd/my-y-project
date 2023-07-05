require 'rails_helper'

RSpec.describe ModalComponent, type: :component do
  let(:title) { 'Test Title' }
  let(:subtitle) { 'Test Subtitle' }
  let(:component) { described_class.new(title:, subtitle:, wide: true) }

  describe '#initialize' do
    it 'initializes with title, subtitle and wide attributes' do
      expect(component.title).to eq(title)
      expect(component.subtitle).to eq(subtitle)
      expect(component.wide).to be_truthy
    end
  end

  describe '#button' do
    let(:button_text) { 'Test Button' }

    it 'renders the button slot when provided' do
      render_inline(described_class.new(title:)) do |component|
        component.button { button_text }
      end

      expect(rendered_component).to have_text(button_text)
    end
  end
end
