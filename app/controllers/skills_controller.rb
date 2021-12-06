class SkillsController < ApplicationController
  skip_before_action :authenticate_user!
  def index
    @skills = Skill.visible(current_tenant)
  end
end
