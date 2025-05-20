class ApplicationController < ActionController::API
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected 
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[username image])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[name email])
  end
  
  def auth_user
    @user = current_user
    if @user.nil?
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end
  end
  

end
