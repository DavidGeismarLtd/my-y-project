module FormResultableSupport
  extend ActiveSupport::Concern

  def update_form_result(form_result_id)
    form_result = FormResult.find_by(id: form_result_id)
    return unless form_result

    form_result.update(form_resultable: self)
  end
end
