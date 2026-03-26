class CommentPolicy < ApplicationPolicy
  def index?  = true
  def create? = true  # any authenticated member can comment

  def destroy?
    owner_or_manager? || record.member_id == member.id
  end
end
