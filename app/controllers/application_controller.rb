class ApplicationController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods

  before_action :authenticate_request
  attr_reader :current_user

  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from ActionController::ParameterMissing, with: :bad_request

  private

  def authenticate_request
    header = request.headers['Authorization']
    token = header.split(' ').last if header

    begin
      decoded = JsonWebToken.decode(token)
      @current_user = Usuario.find(decoded[:user_id])
      @current_permissions = decoded[:authorities] || []
    rescue JWT::DecodeError => e
      render json: { error: "Token inválido ou expirado: #{e.message}" }, status: :unauthorized
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Usuário não encontrado' }, status: :unauthorized
    end
  end

  def authorize_permission(permission)
    unless @current_permissions.include?(permission)
      render json: { error: 'Acesso negado' }, status: :forbidden
    end
  end

  def not_found
    render json: {
      mensagem_usuario: 'Recurso não encontrado',
      mensagem_desenvolvedor: 'Recurso não encontrado no banco de dados'
    }, status: :not_found
  end

  def unprocessable_entity(exception)
    render json: {
      mensagem_usuario: 'Dados inválidos',
      mensagem_desenvolvedor: exception.record.errors.full_messages.join(', ')
    }, status: :unprocessable_entity
  end

  def bad_request(exception)
    render json: {
      mensagem_usuario: 'Requisição inválida',
      mensagem_desenvolvedor: exception.message
    }, status: :bad_request
  end

  def paginate(collection)
    page = params[:page]&.to_i || 0
    size = params[:size]&.to_i || 20

    paginated = collection.page(page + 1).per(size)

    {
      content: paginated,
      total_elements: collection.count,
      total_pages: (collection.count.to_f / size).ceil,
      size: size,
      number: page,
      first: page == 0,
      last: page >= (collection.count.to_f / size).ceil - 1
    }
  end
end
