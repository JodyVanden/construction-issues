class ApplicationPolicy < ActionPolicy::Base
  authorize :member

  alias_rule :edit?, to: :update?
  alias_rule :new?, to: :create?

  private

  def owner? = member.owner?
  def manager? = member.manager?
  def contractor? = member.contractor?
  def owner_or_manager? = owner? || manager?
end
