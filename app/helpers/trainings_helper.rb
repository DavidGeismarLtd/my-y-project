module TrainingsHelper
  def card_partial(count)
   count >= 5 ? 'components/small_card' : 'components/big_card'
  end

  def other_categories(current_category_name)
    Category.pluck(:name) - [current_category_name]
  end
end
