class StaticPagesController < ApplicationController
  def about
    @categories = Category.all
    @editable_fields = EditableFieldsCollection.new(Page.find_by_name('about').editable_fields).collection
  end

  def home
    @categories = Category.all
    @featured_trainings = Training.featured
    @editable_fields = EditableFieldsCollection.new(Page.find_by_name('home').editable_fields).collection
  end

  def thank_you;  end
end
