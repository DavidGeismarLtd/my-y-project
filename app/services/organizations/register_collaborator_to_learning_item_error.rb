module Organizations
  class RegisterCollaboratorToLearningItemError < StandardError
    attr_accessor :collaborator, :learning_item

    def initialize(msg = 'An error happened', collaborator, learning_item, product)
      @collaborator = collaborator
      @learning_item = learning_item
      @product = product
      super(msg)
    end
  end
end
