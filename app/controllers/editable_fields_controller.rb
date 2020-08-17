class EditableFieldsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:update]
  def update
    @field = EditableField.find(params[:id])
    if @field.update(editable_fields_params)
      if @field.image?
        respond_to do |format|
          format.js
        end
      else
        render json: {}, status: 200
      end
    end
  end

  private

  def editable_fields_params
    params.require(:editable_field).permit(:value, :image)
  end
end
