class ProjectPolicy < ApplicationPolicy
  # All authenticated members can browse projects
  def index? = true
  def show? = true

  # Only owners manage the project itself
  def create? = owner?
  def update? = owner?
  def destroy? = owner?
end
