module Organizations
  class CreateAndRegisterCollaboratorToLearningItemService < ApplicationService
    attr_accessor(
      :organization,
      :collaborator,
      :product,
      :learning_item,
      :locale,
      :account
    )

    def initialize(organization:, collaborator:, product:, learning_item:, locale: 'fr')
      self.organization = organization
      self.account = organization.account
      self.collaborator = collaborator
      self.product = product
      self.learning_item = learning_item
      self.locale = locale
      super()
    end

    def call
      create_collaborator!
      register_collaborator_to_learning_item!
    end

    private

    def create_collaborator!
      case account.lms_type
      when 'moodle'
        LearningManagementSystems::Moodle::FindOrCreateUserService.call(user: collaborator)
      when 'three_sixty_learning'
        LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService.call(
          user: collaborator,
          groups:,
          locale:
        )
      when 'rise_up'
        LearningManagementSystems::RiseUp::FindOrCreateUserService.call(
          user: collaborator,
          groups: groups
        )
      when 'canvas_instructure'
        LearningManagementSystems::CanvasInstructure::FindOrCreateUserService.call(
          user: collaborator,
          locale:
        )
      when 'yunoo'
        LearningManagementSystems::Yunoo::InviteUserService.call(
          user: collaborator
        )
      end
    end

    def register_collaborator_to_learning_item!
      RegisterCollaboratorToLearningItemService.call(
        learning_item:,
        product:,
        collaborator:,
        organization:
      )
    end

    def groups
      @groups ||= FindGroupAutomationsService.call([product], account, organization)
    end
  end
end
