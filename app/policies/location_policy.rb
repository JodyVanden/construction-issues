class LocationPolicy < ApplicationPolicy
  # All authenticated members can browse locations
  def index? = true
  def show? = true

  # Owners and managers manage locations
  def create? = owner_or_manager?
  def update? = owner_or_manager?
  def destroy? = owner_or_manager?
end
