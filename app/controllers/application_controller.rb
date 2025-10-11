class ApplicationController < ActionController::API
  before_action :configure_permitted_parameters, if: :devise_controller?

  respond_to :json

  rescue_from JWT::DecodeError, with: :jwt_authentication_failure
  rescue_from JWT::ExpiredSignature, with: :jwt_authentication_failure
  rescue_from JWT::VerificationError, with: :jwt_authentication_failure
  rescue_from JWT::InvalidIssuerError, with: :jwt_authentication_failure
  rescue_from JWT::InvalidIatError, with: :jwt_authentication_failure
  rescue_from JWT::InvalidAudError, with: :jwt_authentication_failure
  rescue_from JWT::InvalidSubError, with: :jwt_authentication_failure
  rescue_from JWT::InvalidJtiError, with: :jwt_authentication_failure
  rescue_from JWT::InvalidPayload, with: :jwt_authentication_failure

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[user_type])
  end

  private

  def jwt_authentication_failure
    render json: { error: "Invalid or expired token" }, status: :unauthorized
  end
end
