# frozen_string_literal: true

class ProductPolicy < AdministrationPolicy
  def export?
    current_account_owner_or_manager_has_access_to?(:index)
  end

  def detach_image_cover?
    current_account_owner_or_manager_has_access_to?(:edit)
  end

  def detach_image_cover_3x1?
    current_account_owner_or_manager_has_access_to?(:edit)
  end

  def detach_image_cover_2x1?
    current_account_owner_or_manager_has_access_to?(:edit)
  end

  def detach_image_cover_5x2?
    current_account_owner_or_manager_has_access_to?(:edit)
  end

  def detach_course_program_pdf?
    current_account_owner_or_manager_has_access_to?(:edit)
  end

  def allow_registration_on_rise_up_waiting_list?
    # feature only for individual learners
    return false if user.account.b2b_only?

    return false if user.account_owner? || user.manager? || user.organization_manager?
    
    record&.allow_registration_on_rise_up_waiting_list && record&.learning_item.is_a?(RiseUp::Training)
  end
end
