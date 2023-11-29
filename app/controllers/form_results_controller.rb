class FormResultsController < ApplicationController
  # POST /form_results
  def create
    # form = Form.find(params[:form_id])
    form_result = FormResult.find_or_initialize_by(session_id: form_result_params[:session_id])
    form_result.data = form_result.data.merge(form_result_params[:data]) # Merge new data with existing
    # form_result.form = form
    form_result.save
  end

  private

  def form_result_params
    params.require(:form_result).permit(:current_step, :session_id, data: {})
  end
end
