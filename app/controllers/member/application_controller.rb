class Member::ApplicationController < ::ApplicationController
  include ActionPolicy::Controller
  authorize :member, through: :current_member

  before_action :set_member

  rescue_from ActionPolicy::Unauthorized do
    redirect_to root_path, alert: "You are not authorized to perform this action."
  end

  private

  def current_member
    @member
  end

  def set_member
    @member = Current.member
  end
end
