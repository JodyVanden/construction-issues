class EventPolicy < ApplicationPolicy
  # Feature-flagged for contractors — undecided, defaults to false per plan
  def index? = owner_or_manager? || (contractor? && contractor_audit_trail_enabled?)

  private

  def contractor_audit_trail_enabled?
    false
  end
end
