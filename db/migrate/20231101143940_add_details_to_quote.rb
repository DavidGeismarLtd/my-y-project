class AddDetailsToQuote < ActiveRecord::Migration[7.0]
  def change
        # to_city:                          
      # to_country:                                                 
      # to_line_1:                         
      # to_line_2:                         
      # to_phone:                         
      # to_postal_code:                     
      # to_tax_number:  
    add_column :quotes, :city, :string
    add_column :quotes, :country, :string
    add_column :quotes, :line_1, :string
    add_column :quotes, :line_2, :string
    add_column :quotes, :phone, :string
    add_column :quotes, :postal_code, :string
    add_column :quotes, :tax_number, :string  
  end
end
