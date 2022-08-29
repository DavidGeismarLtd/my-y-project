class PdfCreationService < ApplicationService
  attr_accessor :file, :template_path

  def initialize(file, template_path)
    self.file = file
    self.template_path = template_path
    super()
  end

  def call
    save_file_locally
    attach_pdf_to_file
  end

  protected

  def pdf
    @pdf ||= ActionController::Base.new.render_to_string(
      file_params
    )
  end

  def attach_pdf_to_file
    file.pdf_record.attach(
      io: File.open(tmp_local_path),
      filename: "#{file.number}.pdf"
    )
  end

  def save_file_locally
    File.open(tmp_local_path, 'wb') do |file|
      file << pdf
    end
  end

  def tmp_local_path
    "/tmp/file-#{file.number}.pdf"
  end

  def file_params
    {
      pdf: "File No. #{file.number}",
      page_size: 'A4',
      template: template_path,
      layout: 'pdf.html',
      orientation: 'Portrait',
      lowquality: true,
      formats: :html,
      encoding: 'utf8',
      zoom: 1,
      dpi: 75,
      locals: {
        file: file
      }
    }
  end
end
