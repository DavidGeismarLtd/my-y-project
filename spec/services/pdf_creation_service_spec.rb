# spec/services/pdf_creation_service_spec.rb

require 'rails_helper'

RSpec.describe PdfCreationService, type: :service do
  let(:filename) { 'test_document' }
  let(:template_path) { 'pdfs/test_template' }
  let(:locals) { { key: 'value' } }
  let(:pdf_content) { 'PDF content' }
  let(:mock_controller) { instance_double(ActionController::Base) }

  subject { described_class.new(filename, template_path, locals, mock_controller) }

  before do
    allow(File).to receive(:open).and_call_original
    allow(mock_controller).to receive(:render_to_string).and_return(pdf_content)
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.filename).to eq(filename)
      expect(subject.template_path).to eq(template_path)
      expect(subject.locals).to eq(locals)
      expect(subject.controller).to eq(mock_controller)
    end
  end

  describe '#call' do
    it 'saves the file locally and returns the file path' do
      expect(subject).to receive(:save_file_locally).and_call_original
      result = subject.call
      expect(result).to eq("/tmp/file-#{filename}.pdf")
      expect(File).to have_received(:open).with("/tmp/file-#{filename}.pdf", 'wb')
    end
  end

  describe '#pdf' do
    it 'renders the pdf content' do
      result = subject.send(:pdf)
      expect(result).to eq(pdf_content)
      expect(mock_controller).to have_received(:render_to_string).with(subject.send(:file_params))
    end
  end

  describe '#save_file_locally' do
    it 'saves the pdf content to a local file' do
      expect(File).to receive(:open).with("/tmp/file-#{filename}.pdf", 'wb')
      subject.send(:save_file_locally)
    end
  end

  describe '#tmp_local_path' do
    it 'returns the temporary local file path' do
      result = subject.send(:tmp_local_path)
      expect(result).to eq("/tmp/file-#{filename}.pdf")
    end
  end

  describe '#file_params' do
    it 'returns the correct file parameters' do
      result = subject.send(:file_params)
      expect(result).to include(
        pdf: filename,
        page_size: 'A4',
        template: template_path,
        layout: 'layouts/pdf',
        orientation: 'Portrait',
        lowquality: true,
        formats: :html,
        encoding: 'utf8',
        zoom: 1,
        dpi: 75,
        locals:
      )
    end
  end
end
