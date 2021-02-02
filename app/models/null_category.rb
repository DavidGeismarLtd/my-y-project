class NullCategory
  attr_reader :description, :name, :subtitle, :long_description

  def label
    'null_category'
  end

  def class
    'Category'
  end

  def id
    'null_category'
  end

  def initialize
    self.name = 'Nos formations'
    self.subtitle = 'Les meilleures, toutes catégories confondues.'
    self.description = 'Que ce soit sous la forme d’un DPC, d’une attestation universitaire ou bien encore d’une masterclass, trouvez ici la formation qui fera de vous un.e meilleur.e professionnel.le.'
    self.long_description = nil
  end

  def programs
    Program.published
  end

  private

  attr_writer :description, :name, :subtitle, :long_description
end
