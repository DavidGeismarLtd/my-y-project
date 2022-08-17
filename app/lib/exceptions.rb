module Exceptions
  class InsufficientCreditOrBudgetErrorForOperation < StandardError
    attr_accessor :collaborator, :learning_item, :product

    def initialize(message = nil, collaborator, learning_item)
      super(message)
      self.collaborator = collaborator
      self.learning_item = learning_item
    end
  end

  class RegisterLearnerToLearningItemError < StandardError
    attr_accessor :collaborator, :learning_item

    def initialize(message = nil, collaborator, learning_item)
      super(message)
      self.collaborator = collaborator
      self.learning_item = learning_item
    end
  end

  class FindOrCreateCollaboratorOn360ServiceError < StandardError
    attr_accessor :collaborator

    def initialize(message = nil, collaborator)
      super(message)
      self.collaborator = collaborator
    end
  end
end
