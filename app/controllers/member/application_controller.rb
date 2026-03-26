class Member::ApplicationController < ::ApplicationController
  before_action :set_member

  private

  def set_member
    @member = Current.member
  end
end
