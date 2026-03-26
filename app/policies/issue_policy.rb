class IssuePolicy < ApplicationPolicy
  def index? = true

  def show?
    owner_or_manager? || assigned_to_member?
  end

  def create?   = owner_or_manager?
  def update?   = owner_or_manager?
  def destroy?  = owner_or_manager?

  # Contractors can update status on issues assigned to them
  def update_status?
    owner_or_manager? || assigned_to_member?
  end

  private

  def assigned_to_member?
    contractor? && record.assigned_to_id == member.id
  end
end
