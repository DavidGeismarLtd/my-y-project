require 'pry'

program = Program.friendly.find('explorer-360learning')

program.yunoo_title_en = 'Explorer 360 learning -- English'
program.save!

binding.pry

puts '1'
