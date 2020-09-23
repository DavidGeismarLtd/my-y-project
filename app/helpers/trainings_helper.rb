module TrainingsHelper
  def other_categories(current_category_name)
    Category.pluck(:name) - [current_category_name]
  end
end
