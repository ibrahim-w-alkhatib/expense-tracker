class Users::RegistrationsController < Devise::RegistrationsController
  def new
    render inertia: "Auth/Signup"
  end
end
