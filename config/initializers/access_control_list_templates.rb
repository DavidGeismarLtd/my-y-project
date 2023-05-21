class AccessControlListTemplate
  def self.account_owner_level
    {
      three_sixty_learning_path: { edit: true, show: true },
      three_sixty_learning_group: { edit: true, show: true },
      three_sixty_learning_course: { edit: true, show: true },
      three_sixty_learning_program: { edit: true, show: true },
      three_sixty_learning_session: { edit: true, show: true },
      page: { edit: true, show: true },
      skill: { edit: true, show: true },
      author: { edit: true, show: true, create: true, destroy: true },
      ticket: { edit: true, show: true, create: true, destroy: true },
      manager: { edit: true, show: true, create: true, destroy: true },
      product: { edit: true, show: true, create: true, destroy: true },
      argument: { edit: true, show: true, create: true, destroy: true },
      category: { edit: true, show: true, create: true, destroy: true },
      customer: { edit: true, show: true },
      app_style: { edit: true, show: true },
      testimonial: { edit: true, show: true, create: true, destroy: true },
      organization: { edit: true, show: true, create: true, destroy: true },
      registration: { show: true, export: true },
      global_config: { edit: true, show: true },
      billing_detail: { edit: true, show: true },
      funding_request: { edit: true, show: true, create: true, destroy: true },
      payment_transaction: { edit: true, show: true, export: true },
      frequently_asked_question: { edit: true, show: true, create: true, destroy: true },
      training_budget_transaction: { edit: true, show: true, create: true, destroy: true }
    }
  end
end