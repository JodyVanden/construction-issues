class PhotoPolicy < ApplicationPolicy
  # All members who can see the issue can see its photos
  def index? = true
  def show?  = true

  # Owners + managers can upload; contractors can upload to assigned issues
  def create?
    owner_or_manager? || (contractor? && assigned_contractor?)
  end

  def destroy? = owner_or_manager?

  private

  def assigned_contractor?
    contractor? && record.issue.assigned_to_id == member.id
  end
end
