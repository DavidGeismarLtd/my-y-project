class PdfCreationService < ApplicationService
  attr_accessor :filename, :template_path, :locals, :controller

  def initialize(filename, template_path, locals, controller = ActionController::Base.new)
    self.filename = filename
    self.template_path = template_path
    self.locals = locals
    self.controller = controller
    super()
  end

  def call
    save_file_locally
    tmp_local_path
  end

  protected

  def pdf
    @pdf ||= controller.render_to_string(file_params)
  end

  def save_file_locally
    File.open(tmp_local_path, 'wb') do |file|
      file << pdf
    end
  end

  def tmp_local_path
    "/tmp/file-#{filename}.pdf"
  end

  def file_params
    {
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
    }
  end
end
