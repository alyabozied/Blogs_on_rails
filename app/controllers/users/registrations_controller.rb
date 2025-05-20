class Users::RegistrationsController < Devise::RegistrationsController
  include RackSessionFix
  respond_to :json
  private 
  def respond_with(resource, opts = {})
    if resource.persisted?
      @token = request.env['warden-jwt_auth.token']
      headers['Authorization'] = @token
      render json: {
        status:{
          code: 200,
          message: 'Signed up successfully.',
          data: UserSerializer.new(resource).serializable_hash[:data][:attributes]
        }
      }
     
    else
      render json: {
        status:{
          message: "User couldn't be created successfully. #{resource.errors.full_messages.to_sentence}"
        }
      }, status: :unprocessable_entity  
    end 
  end
end
