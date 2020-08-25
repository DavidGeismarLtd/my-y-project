class StaticPagesController < ApplicationController

  def about
    @categories = Category.all
    @editable_fields = EditableFieldsCollection.new({
      value: Page.find_by_name('about').editable_fields
    })
  end

  def home
    @categories = Category.all
    @featured_trainings = Training.featured
    editables_config = {
      description: @categories,
      value: Page.find_by_name('home').editable_fields
    }
    @editable_fields = EditableFieldsCollection.new(editables_config)
  end

  def thank_you;  end

end
