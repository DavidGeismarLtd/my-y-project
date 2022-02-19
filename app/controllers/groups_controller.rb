class GroupsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show]
  before_action :set_group

  def show; end

  private

  def set_group
    @group = Group.find(params[:id])
  end
end
