class AddNetherlandsToCountries < ActiveRecord::Migration[6.1]
  def change
    Language.create(
      name: 'Dutch',
      code: 'nl'
    )
  end
end
