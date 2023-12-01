class AddPolymorphicFormResultableToFormResults < ActiveRecord::Migration[7.0]
  def change
    add_reference :form_results, :form_resultable, polymorphic: true, null: true
  end
end
