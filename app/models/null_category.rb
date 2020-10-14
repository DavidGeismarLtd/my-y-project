class NullCategory
  attr_reader :description, :name, :subtitle

  def initialize
    @name = 'Nos formations'
    @subtitle = 'Les meilleures, toutes catégories confondues.'
    @description = "Que ce soit sous la forme d’un DPC, d’une attestation universitaire ou bien encore d’une masterclass, trouvez ici la formation qui fera de vous un.e meilleur.e professionnel.le."
  end

  def programs
    Program.published
  end
end
