module MagicForms
  class FormResultsController < ApplicationController
    skip_before_action :authenticate_user!
    # POST /form_results
    def create
      # form = Form.find(params[:form_id])
      form_result = MagicForms::FormResult.find_or_initialize_by(session_id: form_result_params[:data][:session_id])
      form_result.data = form_result.data.merge(form_result_params[:data]) # Merge new data with existing
      # form_result.form = form
      form_result.current_step = form_result_params[:current_step]
      form_result.save
      # json response with form_result id
      render json: { form_result_id: form_result.id }
    end

    private

    def form_result_params
      params.require(:form_result).permit(:current_step, :session_id, data: {})
    end
  end
end
