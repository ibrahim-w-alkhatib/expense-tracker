class PagesController < ApplicationController
  before_action :authenticate_user!
  
  def home
    render inertia: "Home"
  end
end
