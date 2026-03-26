class OmniauthController < ApplicationController
  allow_unauthenticated_access

  def create
    member = Member::OmniauthHandler.call(request.env["omniauth.auth"])
    start_new_session_for(member)
    redirect_to after_authentication_url
  rescue => err
    Rails.error.report(err, handled: true)
    redirect_to new_session_path, alert: "Google sign-in failed. Please try again."
  end
end
