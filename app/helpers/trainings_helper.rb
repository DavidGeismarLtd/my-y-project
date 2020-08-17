module TrainingsHelper
  def card_partial(count)
   count >= 5 ? 'components/small_card' : 'components/big_card'
  end
end
