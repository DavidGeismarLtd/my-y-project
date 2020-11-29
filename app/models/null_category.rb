class NullCategory
  attr_reader :description, :name, :subtitle, :long_description

  def label
    'null_category'
  end

  def class
    "Category"
  end

  def id
    'null_category'
  end

  def initialize
    @name = 'Nos formations'
    @subtitle = 'Les meilleures, toutes catégories confondues.'
    @description = "Que ce soit sous la forme d’un DPC, d’une attestation universitaire ou bien encore d’une masterclass, trouvez ici la formation qui fera de vous un.e meilleur.e professionnel.le."
    @long_description = nil
  end

  def programs
    Program.published
  end
end
