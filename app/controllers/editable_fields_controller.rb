class EditableFieldsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:update]
  def update
    field = EditableField.find(params[:id])
    render json: {}, status: 200 if field.update(editable_fields_params)
  end


  private

  def editable_fields_params
    params.require(:editable_field).permit(:value, :image)
  end
end
