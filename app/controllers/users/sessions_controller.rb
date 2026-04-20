class Users::SessionsController < Devise::SessionsController
  def new
    render inertia: "Auth/Login"
  end
end
