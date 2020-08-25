class EditableFieldsController < ApplicationController
   protect_from_forgery unless: -> { request.format.json? }, only: [:update]
  def update
    respond_to do |format|
      @field = EditableField.find(params[:id])
      binding.pry
      if @field.update(editable_fields_params)
        if @field.image?
            format.js
        else
          format.json { render json: {}, status: 200 }
        end
      end
    end
  end

  private

  def editable_fields_params
    params.require(:editable_field).permit(:value, :image)
  end
end
