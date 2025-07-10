class EditableFieldsController < ApplicationController
  before_action :authenticate_user!

  protect_from_forgery unless: -> { request.format.json? }, only: [:update]

  def update
    respond_to do |format|
      Mobility.with_locale(params[:locale]) do
        @field = EditableField.find(params[:id])
        authorize @field
        if @field.update(editable_fields_params)
          if @field.image?
            format.js
          else
            format.json { render json: {}, status: 200 }
          end
        end
      end
    end
  end

  private

  def editable_fields_params
    params.require(:editable_field).permit(:value, :image)
  end
end
